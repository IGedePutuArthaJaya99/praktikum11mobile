import 'package:flutter/material.dart';
import 'package:praktikum11/db_helper.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();

  List<Map<String, dynamic>> _items = [];
  void _refreshItems() async {
    final data = await DBHelper.getItems();
    setState(() => _items = data);
  }

  Future<void> _updateItem(int id, String title, String? description) async {
    await DBHelper.updateItem(id, title, description);
    _refreshItems();
  }

  Future<void> _createItem(String title, String? description) async {
    await DBHelper.createItem(title, description);
    _refreshItems();
  }

  Future<void> _deleteItem(int id) async {
    await DBHelper.deleteItem(id);
    _refreshItems();
  }

  @override
  void initState() {
    super.initState();
    _refreshItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("SQLite CRUD")),
      body: ListView.builder(
        itemCount: _items.length,
        itemBuilder: (context, index) => ListTile(
          title: Text(_items[index]['title']),
          subtitle: Text(_items[index]['description'] ?? ''),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => _openFormModal(id: _items[index]['id']),
                icon: const Icon(Icons.edit, color: Colors.blue),
              ),
              IconButton(
                onPressed: () => _deleteItem(_items[index]['id']),
                icon: const Icon(Icons.delete, color: Colors.red),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openFormModal,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openFormModal({int? id}) async {
    if (id != null) {
      final existingItem = _items.firstWhere((element) => element['id'] == id);
      titleController.text = existingItem['title'] ?? '';
      descriptionController.text = existingItem['description'] ?? '';
    } else {
      titleController.clear();
      descriptionController.clear();
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          top: 15,
          left: 15,
          right: 15,
          bottom: MediaQuery.of(context).viewInsets.bottom + 120,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(hintText: 'Title'),
            ),

            const SizedBox(height: 10),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(hintText: 'Description'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (id != null) {
                  await _updateItem(
                    id,
                    titleController.text,
                    descriptionController.text,
                  );
                } else {
                  await _createItem(
                    titleController.text,
                    descriptionController.text,
                  );
                }
                _refreshItems();
                Navigator.of(context).pop();
              },
              child: Text(id == null ? 'Create New' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }
}
