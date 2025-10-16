import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'dart:async';

final dbHelper = DatabaseHelper();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dbHelper.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SQLite CRUD Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _output = 'No data yet — perform an action below.';
  bool _loading = false;

  Future<void> _runAction(FutureOr<void> Function() action) async {
    setState(() => _loading = true);
    await action();
    setState(() => _loading = false);
  }

  Future<void> _insert() async {
    final id = await dbHelper.insert({
      DatabaseHelper.columnName: 'John Doe',
      DatabaseHelper.columnAge: 24,
    });
    setState(() => _output = 'Inserted row id: $id');
  }

  Future<void> _query() async {
    final rows = await dbHelper.queryAllRows();
    setState(() => _output = rows.isEmpty ? 'No data found.' : rows.toString());
  }

  Future<void> _update() async {
    final rowsAffected = await dbHelper.update({
      DatabaseHelper.columnId: 1,
      DatabaseHelper.columnName: 'Mike Updated',
      DatabaseHelper.columnAge: 29,
    });
    setState(() => _output = 'Updated $rowsAffected row(s).');
  }

  Future<void> _delete() async {
    final rowsDeleted = await dbHelper.delete(1);
    setState(() => _output = 'Deleted $rowsDeleted row(s).');
  }

  Future<void> _find() async {
    final row = await dbHelper.queryRow(1);
    setState(() => _output = row == null ? 'No record found.' : row.toString());
  }

  Future<void> _deleteAll() async {
    final count = await dbHelper.deleteAll();
    setState(() => _output = 'Deleted $count record(s).');
  }

  Widget _buildButton(
      String label, IconData icon, FutureOr<void> Function() onPressed,
      {Color? color}) {
    return ElevatedButton.icon(
      icon: Icon(icon, size: 22),
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? Colors.teal,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 45),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: () => _runAction(onPressed),
      label: Text(label, style: const TextStyle(fontSize: 16)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SQLite CRUD Example'),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.teal, Colors.greenAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _output,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(),
              )
            else
              Column(
                children: [
                  _buildButton('Insert Record', Icons.add, _insert),
                  const SizedBox(height: 8),
                  _buildButton('Query All', Icons.list, _query),
                  const SizedBox(height: 8),
                  _buildButton('Update ID 1', Icons.edit, _update),
                  const SizedBox(height: 8),
                  _buildButton('Delete ID 1', Icons.delete, _delete,
                      color: Colors.redAccent),
                  const SizedBox(height: 8),
                  _buildButton('Find by ID (1)', Icons.search, _find),
                  const SizedBox(height: 8),
                  _buildButton('Delete All', Icons.clear_all, _deleteAll,
                      color: Colors.orangeAccent),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
