import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/book.dart';
import '../models/category.dart';
import '../models/loan.dart';
import '../models/member.dart';

/// All database work is here (SQLite using the sqflite package).
///
/// Tables:
///   categories (1) ---- (many) books      -> one-to-many
///   books (many) ---- loans ---- (many) members  -> many-to-many (bonus)
class DatabaseHelper {
  // Singleton: one shared instance in the whole app
  static final DatabaseHelper instance = DatabaseHelper._();
  DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _openDb();
    return _db!;
  }

  Future<Database> _openDb() async {
    final path = join(await getDatabasesPath(), 'library.db');
    return openDatabase(
      path,
      version: 1,
      // Foreign keys are OFF by default in SQLite, so we turn them on
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE
          )
        ''');
        await db.execute('''
          CREATE TABLE books (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            author TEXT NOT NULL,
            category_id INTEGER NOT NULL,
            FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE RESTRICT
          )
        ''');
        await db.execute('''
          CREATE TABLE members (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE loans (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            book_id INTEGER NOT NULL,
            member_id INTEGER NOT NULL,
            loan_date TEXT NOT NULL,
            return_date TEXT,
            FOREIGN KEY (book_id) REFERENCES books (id) ON DELETE RESTRICT,
            FOREIGN KEY (member_id) REFERENCES members (id) ON DELETE RESTRICT
          )
        ''');
      },
    );
  }

  // ---------------- Categories (full CRUD) ----------------

  Future<List<Category>> getCategories() async {
    final db = await database;
    final rows = await db.query('categories', orderBy: 'name');
    return rows.map(Category.fromMap).toList();
  }

  Future<void> insertCategory(String name) async {
    final db = await database;
    await db.insert('categories', {'name': name});
  }

  Future<void> updateCategory(int id, String name) async {
    final db = await database;
    await db.update('categories', {'name': name}, where: 'id = ?', whereArgs: [id]);
  }

  // Throws if the category still has books (ON DELETE RESTRICT)
  Future<void> deleteCategory(int id) async {
    final db = await database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------- Books (full CRUD + search/filter) ----------------

  Future<List<Book>> getBooks({String search = '', int? categoryId}) async {
    final db = await database;
    final conditions = <String>[];
    final args = <Object?>[];

    if (search.isNotEmpty) {
      conditions.add('(b.title LIKE ? OR b.author LIKE ?)');
      args.add('%$search%');
      args.add('%$search%');
    }
    if (categoryId != null) {
      conditions.add('b.category_id = ?');
      args.add(categoryId);
    }
    final whereSql = conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}';

    final rows = await db.rawQuery('''
      SELECT b.id, b.title, b.author, b.category_id,
             c.name AS category_name,
             (SELECT COUNT(*) FROM loans l
               WHERE l.book_id = b.id AND l.return_date IS NULL) AS active_loans
      FROM books b
      JOIN categories c ON c.id = b.category_id
      $whereSql
      ORDER BY b.title
    ''', args);
    return rows.map(Book.fromMap).toList();
  }

  Future<List<Book>> getAvailableBooks() async {
    final all = await getBooks();
    return all.where((b) => !b.isBorrowed).toList();
  }

  Future<void> insertBook(Book book) async {
    final db = await database;
    await db.insert('books', book.toMap());
  }

  Future<void> updateBook(Book book) async {
    final db = await database;
    await db.update('books', book.toMap(), where: 'id = ?', whereArgs: [book.id]);
  }

  // Throws if the book has loan records (ON DELETE RESTRICT)
  Future<void> deleteBook(int id) async {
    final db = await database;
    await db.delete('books', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------- Members (full CRUD) ----------------

  Future<List<Member>> getMembers() async {
    final db = await database;
    final rows = await db.query('members', orderBy: 'name');
    return rows.map(Member.fromMap).toList();
  }

  Future<void> insertMember(Member member) async {
    final db = await database;
    await db.insert('members', member.toMap());
  }

  Future<void> updateMember(Member member) async {
    final db = await database;
    await db.update('members', member.toMap(), where: 'id = ?', whereArgs: [member.id]);
  }

  // Throws if the member has loan records (ON DELETE RESTRICT)
  Future<void> deleteMember(int id) async {
    final db = await database;
    await db.delete('members', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------- Loans ----------------

  Future<List<Loan>> getLoans({bool onlyActive = false}) async {
    final db = await database;
    final whereSql = onlyActive ? 'WHERE l.return_date IS NULL' : '';
    final rows = await db.rawQuery('''
      SELECT l.id, l.book_id, l.member_id, l.loan_date, l.return_date,
             b.title AS book_title, m.name AS member_name
      FROM loans l
      JOIN books b ON b.id = l.book_id
      JOIN members m ON m.id = l.member_id
      $whereSql
      ORDER BY l.id DESC
    ''');
    return rows.map(Loan.fromMap).toList();
  }

  Future<void> borrowBook(int bookId, int memberId) async {
    final db = await database;
    await db.insert('loans', {
      'book_id': bookId,
      'member_id': memberId,
      'loan_date': _today(),
    });
  }

  Future<void> returnBook(int loanId) async {
    final db = await database;
    await db.update('loans', {'return_date': _today()},
        where: 'id = ?', whereArgs: [loanId]);
  }

  // yyyy-MM-dd
  String _today() => DateTime.now().toIso8601String().substring(0, 10);
}
