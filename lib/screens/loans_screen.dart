import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/loan.dart';
import '../widgets/common.dart';

/// Main screen 4: borrow and return books (links books and members)
class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  final db = DatabaseHelper.instance;
  List<Loan> loans = [];
  bool onlyActive = false; // filter: show only books not returned yet
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final result = await db.getLoans(onlyActive: onlyActive);
    if (!mounted) return;
    setState(() {
      loans = result;
      loading = false;
    });
  }

  Future<void> showBorrowDialog() async {
    final books = await db.getAvailableBooks();
    final members = await db.getMembers();
    if (!mounted) return;

    if (books.isEmpty || members.isEmpty) {
      showMessage(context, 'You need at least one available book and one member',
          isError: true);
      return;
    }

    final formKey = GlobalKey<FormState>();
    int? bookId;
    int? memberId;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Borrow a book'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Book'),
                items: books
                    .map((b) => DropdownMenuItem<int>(value: b.id, child: Text(b.title)))
                    .toList(),
                onChanged: (value) => bookId = value,
                validator: (value) => value == null ? 'Choose a book' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Member'),
                items: members
                    .map((m) => DropdownMenuItem<int>(value: m.id, child: Text(m.name)))
                    .toList(),
                onChanged: (value) => memberId = value,
                validator: (value) => value == null ? 'Choose a member' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Borrow'),
          ),
        ],
      ),
    );

    if (saved != true) return;
    await db.borrowBook(bookId!, memberId!);
    await loadData();
    if (!mounted) return;
    showMessage(context, 'Book borrowed');
  }

  Future<void> returnBook(Loan loan) async {
    await db.returnBook(loan.id);
    await loadData();
    if (!mounted) return;
    showMessage(context, 'Book returned');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loans')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: showBorrowDialog,
        icon: const Icon(Icons.add),
        label: const Text('Borrow'),
      ),
      body: Column(
        children: [
          // Filter: all loans / active loans only
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Expanded(child: Text('Show only not returned')),
                Switch(
                  value: onlyActive,
                  onChanged: (value) {
                    setState(() => onlyActive = value);
                    loadData();
                  },
                ),
              ],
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
    if (loans.isEmpty) {
      return const EmptyState(icon: Icons.swap_horiz, message: 'No loans yet');
    }
    return ListView.builder(
      itemCount: loans.length,
      itemBuilder: (context, index) {
        final loan = loans[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            isThreeLine: true,
            title: Text(loan.bookTitle),
            subtitle: Text(
              'Member: ${loan.memberName}\n'
              'Borrowed: ${loan.loanDate}'
              '${loan.isReturned ? '  •  Returned: ${loan.returnDate}' : ''}',
            ),
            trailing: loan.isReturned
                ? const Icon(Icons.check_circle, color: Colors.green)
                : TextButton(
                    onPressed: () => returnBook(loan),
                    child: const Text('Return'),
                  ),
          ),
        );
      },
    );
  }
}
