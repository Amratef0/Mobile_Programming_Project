import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/book.dart';
import '../models/category.dart';
import '../widgets/common.dart';

/// Add a new book, or edit an existing one (if [book] is passed)
class BookFormScreen extends StatefulWidget {
  final Book? book;

  const BookFormScreen({super.key, this.book});

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final db = DatabaseHelper.instance;
  final formKey = GlobalKey<FormState>();
  late final TextEditingController titleController;
  late final TextEditingController authorController;

  List<Category> categories = [];
  int? selectedCategoryId;
  bool loading = true;

  bool get isEditing => widget.book != null;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.book?.title ?? '');
    authorController = TextEditingController(text: widget.book?.author ?? '');
    selectedCategoryId = widget.book?.categoryId;
    loadCategories();
  }

  @override
  void dispose() {
    titleController.dispose();
    authorController.dispose();
    super.dispose();
  }

  Future<void> loadCategories() async {
    final cats = await db.getCategories();
    if (!mounted) return;
    setState(() {
      categories = cats;
      loading = false;
    });
  }

  Future<void> save() async {
    // Runs all the validators. Stops if any field is invalid.
    if (!formKey.currentState!.validate()) return;

    final book = Book(
      id: widget.book?.id,
      title: titleController.text.trim(),
      author: authorController.text.trim(),
      categoryId: selectedCategoryId!,
    );

    if (isEditing) {
      await db.updateBook(book);
    } else {
      await db.insertBook(book);
    }
    if (!mounted) return;
    Navigator.pop(context, 'Book saved');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Book' : 'Add Book')),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    // A book needs a category (foreign key), so we need at least one
    if (categories.isEmpty) {
      return const EmptyState(
        icon: Icons.category,
        message: 'Add a category first (Categories tab)',
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: formKey,
        child: ListView(
          children: [
            TextFormField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Title is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: authorController,
              decoration: const InputDecoration(
                labelText: 'Author',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Author is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: selectedCategoryId,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: categories
                  .map((c) => DropdownMenuItem<int>(value: c.id, child: Text(c.name)))
                  .toList(),
              onChanged: (value) => selectedCategoryId = value,
              validator: (value) => value == null ? 'Choose a category' : null,
            ),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
