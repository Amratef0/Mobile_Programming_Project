import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/book.dart';
import '../models/category.dart';
import '../widgets/common.dart';
import 'book_details_screen.dart';
import 'book_form_screen.dart';

/// Main screen 1: list of books with search + category filter
class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final db = DatabaseHelper.instance;
  final searchController = TextEditingController();

  List<Book> books = [];
  List<Category> categories = [];
  int? selectedCategoryId; // null = all categories
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    final cats = await db.getCategories();
    final result = await db.getBooks(
      search: searchController.text.trim(),
      categoryId: selectedCategoryId,
    );
    if (!mounted) return;
    setState(() {
      categories = cats;
      books = result;
      loading = false;
    });
  }

  // Opens another screen, and reloads the list if something changed
  Future<void> openScreen(Widget screen) async {
    final message = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
    if (message != null) {
      await loadData();
      if (!mounted) return;
      showMessage(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Books')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openScreen(const BookFormScreen()),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Search box
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: 'Search by title or author',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => loadData(),
            ),
          ),
          // Category filter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButton<int?>(
              isExpanded: true,
              value: selectedCategoryId,
              hint: const Text('All categories'),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('All categories'),
                ),
                ...categories.map(
                  (c) => DropdownMenuItem<int?>(value: c.id, child: Text(c.name)),
                ),
              ],
              onChanged: (value) {
                setState(() => selectedCategoryId = value);
                loadData();
              },
            ),
          ),
          Expanded(child: buildList()),
        ],
      ),
    );
  }

  Widget buildList() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (books.isEmpty) {
      return const EmptyState(icon: Icons.menu_book, message: 'No books found');
    }
    return ListView.builder(
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            leading: const Icon(Icons.book),
            title: Text(book.title),
            subtitle: Text('${book.author} • ${book.categoryName}'),
            trailing: Text(
              book.isBorrowed ? 'Borrowed' : 'Available',
              style: TextStyle(
                color: book.isBorrowed ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
            // Pass the selected book to the details screen
            onTap: () => openScreen(BookDetailsScreen(book: book)),
          ),
        );
      },
    );
  }
}
