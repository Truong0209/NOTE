import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ghi Chú Cá Nhân',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

// Model Ghi chú
class Note {
  String title;
  String content;
  DateTime createdAt;
  Note({required this.title, required this.content, required this.createdAt});
}

// Màn hình chính
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> notes = [];

  void _deleteNote(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc muốn xóa ghi chú này?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          TextButton(
            onPressed: () {
              setState(() { notes.removeAt(index); });
              Navigator.pop(ctx);
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ghi chú của tôi'), backgroundColor: Colors.blue[100]),
      body: notes.isEmpty
          ? const Center(child: Text('Chưa có ghi chú nào. Hãy nhấn + để thêm!'))
          : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (ctx, i) => Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(notes[i].title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${notes[i].content}\n${DateFormat('dd/MM HH:mm').format(notes[i].createdAt)}'),
                  isThreeLine: true,
                  onTap: () async {
                    final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => EditNoteScreen(note: notes[i])));
                    if (result != null) setState(() { notes[i] = result; });
                  },
                  onLongPress: () => _deleteNote(i),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const EditNoteScreen()));
          if (result != null) setState(() { notes.insert(0, result); });
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// Màn hình Thêm/Sửa
class EditNoteScreen extends StatefulWidget {
  final Note? note;
  const EditNoteScreen({super.key, this.note});
  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  late TextEditingController _tController;
  late TextEditingController _cController;

  @override
  void initState() {
    _tController = TextEditingController(text: widget.note?.title ?? '');
    _cController = TextEditingController(text: widget.note?.content ?? '');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.note == null ? 'Thêm ghi chú' : 'Sửa ghi chú')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _tController, decoration: const InputDecoration(labelText: 'Tiêu đề')),
            const SizedBox(height: 20),
            Expanded(child: TextField(controller: _cController, maxLines: null, decoration: const InputDecoration(hintText: 'Nội dung...'))),
            ElevatedButton(
              onPressed: () {
                if (_tController.text.isEmpty) return;
                Navigator.pop(context, Note(title: _tController.text, content: _cController.text, createdAt: widget.note?.createdAt ?? DateTime.now()));
              },
              child: const Text('LƯU'),
            )
          ],
        ),
      ),
    );
  }
}