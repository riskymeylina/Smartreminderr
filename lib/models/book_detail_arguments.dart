import 'book_model.dart';

enum BookDetailOrigin {
  home,
  borrowing,
  returnBook,
}

class BookDetailArguments {
  final BookModel? book;
  final BookDetailOrigin origin;
  final Map<String, dynamic>? borrowingData;

  const BookDetailArguments({
    this.book,
    this.origin = BookDetailOrigin.home,
    this.borrowingData,
  });
}
