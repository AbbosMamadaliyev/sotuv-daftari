import 'package:sotuv_daftari/domain/entities/book.dart';

/// Read side: the whole book as one consistent snapshot.
abstract interface class BookRepository {
  /// Emits the current book on listen and a fresh one after every committed
  /// write to any record table.
  Stream<Book> watchBook();

  Future<Book> loadBook();
}
