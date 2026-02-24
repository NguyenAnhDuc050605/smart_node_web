import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../providers/note_provider.dart';

class EditScreen extends StatefulWidget {
  final Note note;
  const EditScreen({Key? key, required this.note}) : super(key: key);

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  late TextEditingController _titleCtrl;
  late TextEditingController _contentCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.note.title);
    _contentCtrl = TextEditingController(text: widget.note.content);
  }

  Future<void> _saveAndReturn() async {
    final provider = Provider.of<NoteProvider>(context, listen: false);
    final updated = Note(
      id: widget.note.id,
      title: _titleCtrl.text.trim(),
      content: _contentCtrl.text.trim(),
      updatedAt: DateTime.now(),
    );
    await provider.addOrUpdate(updated);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await _saveAndReturn();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Soạn ghi chú'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                    hintText: 'Tiêu đề', border: InputBorder.none),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                maxLines: 1,
              ),
              Expanded(
                child: TextField(
                  controller: _contentCtrl,
                  decoration: InputDecoration(
                      hintText: 'Nội dung...', border: InputBorder.none),
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
