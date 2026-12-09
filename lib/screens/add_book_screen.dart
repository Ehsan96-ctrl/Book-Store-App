
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/book.dart';

class AddBookScreen extends StatefulWidget {
  final Book? book;
  final int? bookIndex;

  const AddBookScreen({
    super.key,
    this.book,
    this.bookIndex,
  });

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController titleController;
  late TextEditingController authorController;
  late TextEditingController priceController;

  bool isAvailable = true;

  bool get isEditing => widget.book != null;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(
      text: widget.book?.title ?? '',
    );

    authorController = TextEditingController(
      text: widget.book?.author ?? '',
    );

    priceController = TextEditingController(
      text: widget.book?.price.toString() ?? '',
    );

    isAvailable = widget.book?.isAvailable ?? true;
  }

  @override
  void dispose() {
    titleController.dispose();
    authorController.dispose();
    priceController.dispose();
    super.dispose();
  }

  void saveBook() {
    if (!formKey.currentState!.validate()) return;

    final price = double.tryParse(priceController.text);

    if (price == null) return;

    final book = Book(
      title: titleController.text.trim(),
      author: authorController.text.trim(),
      price: price,
      isAvailable: isAvailable,
    );

    final box = Hive.box<Book>('books');

    if (isEditing) {
      box.putAt(widget.bookIndex!, book);
    } else {
      box.add(book);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEditing ? 'Book updated successfully!' : 'Book added successfully!',
        ),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Book' : 'Add New Book'),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Book Title',
                  prefixIcon: Icon(Icons.book),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter book title';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: authorController,
                decoration: const InputDecoration(
                  labelText: 'Author',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter author name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Price (EGP)',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter price';
                  }

                  final price = double.tryParse(value);

                  if (price == null || price < 0) {
                    return 'Enter a valid price';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 18),

              SwitchListTile(
                title: const Text('Is Available?'),
                value: isAvailable,
                activeColor: const Color(0xFF7950E8),
                onChanged: (value) {
                  setState(() {
                    isAvailable = value;
                  });
                },
              ),

              const SizedBox(height: 25),

              ElevatedButton(
                onPressed: saveBook,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7950E8),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
                child: Text(
                  isEditing ? 'Update Book' : 'Save Book',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
