class Loan {
  final int id;
  final int bookId;
  final int memberId;
  final String bookTitle; // from JOIN
  final String memberName; // from JOIN
  final String loanDate;
  final String? returnDate; // null = not returned yet

  Loan({
    required this.id,
    required this.bookId,
    required this.memberId,
    required this.bookTitle,
    required this.memberName,
    required this.loanDate,
    this.returnDate,
  });

  bool get isReturned => returnDate != null;

  factory Loan.fromMap(Map<String, Object?> map) {
    return Loan(
      id: map['id'] as int,
      bookId: map['book_id'] as int,
      memberId: map['member_id'] as int,
      bookTitle: map['book_title'] as String,
      memberName: map['member_name'] as String,
      loanDate: map['loan_date'] as String,
      returnDate: map['return_date'] as String?,
    );
  }
}
