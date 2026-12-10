import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/book.dart';
import '../widgets/common.dart';
import 'book_form_screen.dart';

/// Shows one book (data is passed from the list). Edit and delete from here.
class BookDetailsScreen extends StatelessWidget {
  final Book book;

  const BookDetailsScreen({super.key, required this.book});

  Future<void> _edit(BuildContext context) async {
    final message = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => BookFormScreen(book: book)),
    );
    if (message != null && context.mounted) {
      Navigator.pop(context, message); // go back to the list and refresh it
    }
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await confirmDelete(context, book.title);
    if (!confirmed || !context.mounted) return;

    try {
      await DatabaseHelper.instance.deleteBook(book.id!);
      if (!context.mounted) return;
      Navigator.pop(context, 'Book deleted');
    } catch (e) {
      // The foreign key (RESTRICT) blocks deleting a book that has loans
      if (!context.mounted) return;
      showMessage(
        context,
        'Cannot delete: this book has loan records',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit',
            onPressed: () => _edit(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Delete',
            onPressed: () => _delete(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              book.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              'Author: ${book.author}',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'Category: ${book.categoryName}',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'Status: ${book.isBorrowed ? 'Borrowed' : 'Available'}',
              style: TextStyle(
                fontSize: 18,
                color: book.isBorrowed ? Colors.red : Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
