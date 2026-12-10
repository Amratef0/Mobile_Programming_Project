class Book {
  final int? id;
  final String title;
  final String author;
  final int categoryId;
  final String categoryName; // comes from the JOIN with categories
  final bool isBorrowed; // true if the book has a loan that is not returned

  Book({
    this.id,
    required this.title,
    required this.author,
    required this.categoryId,
    this.categoryName = '',
    this.isBorrowed = false,
  });

  factory Book.fromMap(Map<String, Object?> map) {
    return Book(
      id: map['id'] as int,
      title: map['title'] as String,
      author: map['author'] as String,
      categoryId: map['category_id'] as int,
      categoryName: (map['category_name'] as String?) ?? '',
      isBorrowed: ((map['active_loans'] as int?) ?? 0) > 0,
    );
  }

  Map<String, Object?> toMap() {
    return {'title': title, 'author': author, 'category_id': categoryId};
  }
}
