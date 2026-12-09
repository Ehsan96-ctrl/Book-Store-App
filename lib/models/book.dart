import 'package:hive/hive.dart';
part 'book.g.dart';

@HiveType(typeId: 0)
class Book {
  @HiveField(0)
  String title;

  @HiveField(1)
  String author;

  @HiveField(2)
  double price;

  @HiveField(3)
  bool isAvailable;

  Book({
    required this.title,
    required this.author,
    required this.price,
    required this.isAvailable,
  });
}
