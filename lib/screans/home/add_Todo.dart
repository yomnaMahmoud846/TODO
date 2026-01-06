import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart.';

class Home extends StatefulWidget {
  const Home({super.key, this.todo});
  final Map? todo;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final TextEditingController _textcontroller = TextEditingController();
  final TextEditingController _decorationcontroller = TextEditingController();

  bool iscompleted = false;
  bool isEdit = false;

  ///create todo
  Future<void> createNote() async {
    final uri = "https://api.nstack.in/v1/todos";
    final url = Uri.parse(uri);
    final body = {
      "title": _textcontroller.text,
      "description": _decorationcontroller.text,
      "is_completed": iscompleted,
    };
    final response = await http.post(
      url,
      body: jsonEncode(body),
      headers: {
        "accept": "application/json",
        "Content_Type": 'application/json',
      },
    );
    print(response.body);
    if (response.statusCode == 201) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Note create")));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Somthing went wrong")));
    }
  }

  ///update todo
  Future<void> updateNote() async {
    final id = widget.todo?['_id'];
    final uri = "https://api.nstack.in/v1/todos/$id";
    final url = Uri.parse(uri);
    final body = {
      "title": _textcontroller.text,
      "description": _decorationcontroller.text,
      "is_compleated": iscompleted,
    };
    final response = await http.put(
      url,
      body: jsonEncode(body),
      headers: {
        "accept": "application/json",
        "Content_Type": 'application/json',
      },
    );
    if (response.statusCode == 200) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Note updated")));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Somthing went wrong")));
    }
  }

  @override
  void initState() {
    final todo = widget.todo;
    if (todo != null) {
      isEdit = true;
      _textcontroller.text = todo['title'];
      _decorationcontroller.text = todo['description'];
      iscompleted = todo['iscompleted'];
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            SizedBox(height: 40),
            Text(
              isEdit ? "Edit Note" : "Add Note",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
            ),

            ///
            Row(
              children: [
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.emailAddress,
                    controller: _textcontroller,
                    decoration: InputDecoration(hintText: "Title"),
                  ),
                ),
                SizedBox(width: 20),
                Switch(
                  value: iscompleted,
                  onChanged: (value) {
                    setState(() {
                      iscompleted = !iscompleted;
                    });
                  },
                ),
              ],
            ),
            TextField(
              keyboardType: TextInputType.multiline,
              controller: _decorationcontroller,
              maxLines: 5,
              decoration: InputDecoration(hintText: "Description"),
            ),

            SizedBox(height: 20),

            ///
            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
                onPressed: isEdit ? updateNote : createNote,
                child: Text(
                  isEdit ? "update Note" : "Add Note",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
