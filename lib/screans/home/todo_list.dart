import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart.';
import 'package:todo/screans/home/add_Todo.dart';
import 'package:http/http.dart' as http;

class TodoList extends StatefulWidget {
  const TodoList({super.key});

  @override
  State<TodoList> createState() => _TodoListState();
}

class _TodoListState extends State<TodoList> {


  ///navigate to add note
  Future<void> navigateToAddNote() async {
    final route = MaterialPageRoute(builder: (c) => Home());
    await Navigator.push(context, route);
    setState(() {
      getNote();
    });
  }

  ///edit
  Future<void> navigateToEdit(Map item) async {
    final route = MaterialPageRoute(builder: (c) => Home(todo: item));
    await Navigator.push(context, route);
    setState(() { 
      getNote();
    });
  }

  ///delete
  Future<void> deleteNote(String id) async {
    final uri = "https://api.nstack.in/v1/todos/$id";
    final url = Uri.parse(uri);
    final response = await http.delete(url);
    if (response.statusCode == 200) {
      setState(() {
        getNote();
      });
    } else {
      return;
    }
  }

  

  ///list
  List items = [];

  bool isloading = false;

  Future<void> gettNote() async {
    final uri = "";
    final url = Uri.parse(uri);
    final response = await http.get(url);
    final jeson = jsonDecode(response.body) as Map;
    final result = jeson['items'] as List;
    setState(() {
      items = result;
    });
  }

  ///get todo
  Future<void> getNote() async {
    setState(() {
      isloading = true;
    });
    final uri = "https//api.nstack.in/v1/todos?page=1&limt=10";
    final url = Uri.parse(uri);
    final response = await http.get(url);
    final json = jsonDecode(response.body) as Map;
    final result = json['items'] as List;

    setState(() {
      items = result;
      isloading = false;
    });
  }

  @override
  void initState() {
    getNote();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Notes")),
      body: RefreshIndicator(
        onRefresh: getNote,
        child: isloading
            ? Center(child: CircleAvatar())
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    leading: CircleAvatar(child: Text("${index + 1}")),
                    title: Text("data"),
                    trailing: PopupMenuButton(
                      onSelected: (value) {
                        if (value == "Edit") {
                          navigateToEdit(item);
                        } else if (value == "Delete") {
                          deleteNote(item['_id']);
                        }
                      },
                      itemBuilder: (context) {
                        return [
                          PopupMenuItem(value: "Edit", child: Text("Edit")),
                          PopupMenuItem(value: "Delete", child: Text("Delete")),
                        ];
                      },
                    ),
                  );
                },
              ),
      ),

      ///
      floatingActionButton: FloatingActionButton(
        onPressed: navigateToAddNote,
        child: Icon(Icons.add),
      ),
    );
  }
}
