
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/book.dart';
import 'add_book_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final searchController = TextEditingController();
  String searchText = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookBox = Hive.box<Book>('books');

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Library'),
        centerTitle: true,
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF7950E8),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddBookScreen(),
            ),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchText = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search for a book...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    setState(() {
                      searchText = '';
                    });
                  },
                ),
                filled: true,
                fillColor: const Color(0xFF242638),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(
            child: ValueListenableBuilder(
              valueListenable: bookBox.listenable(),
              builder: (context, Box<Book> box, _) {
                if (box.isEmpty) {
                  return const Center(
                    child: Text('No books yet!'),
                  );
                }

                final filteredBooks = box.values
                    .toList()
                    .asMap()
                    .entries
                    .where((entry) {
                  return entry.value.title
                      .toLowerCase()
                      .contains(searchText);
                })
                    .toList();

                if (filteredBooks.isEmpty) {
                  return const Center(
                    child: Text('No books found!'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filteredBooks.length,
                  itemBuilder: (context, index) {
                    final entry = filteredBooks[index];
                    final book = entry.value;
                    final originalIndex = entry.key;

                    return Card(
                      color: const Color(0xFF242638),
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),

                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFF7950E8),
                          child: Icon(
                            Icons.menu_book,
                            color: Colors.white,
                          ),
                        ),

                        title: Text(
                          book.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),

                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Author: ${book.author}'),
                              const SizedBox(height: 5),
                              Text('Price: ${book.price} EGP'),
                              const SizedBox(height: 5),
                              Text(
                                book.isAvailable
                                    ? 'Available'
                                    : 'Out of Stock',
                                style: TextStyle(
                                  color: book.isAvailable
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.amber,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddBookScreen(
                                      book: book,
                                      bookIndex: originalIndex,
                                    ),
                                  ),
                                );
                              },
                            ),

                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              onPressed: () {
                                box.deleteAt(originalIndex);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
