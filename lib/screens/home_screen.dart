import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../models/note.dart';
import '../providers/note_provider.dart';
import 'edit_screen.dart';

class HomeScreen extends StatefulWidget {
  final String studentNameLabel;
  const HomeScreen({Key? key, required this.studentNameLabel})
      : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';
  final _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.studentNameLabel),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v.trim()),
                decoration: InputDecoration(
                  hintText: 'Tìm kiếm theo tiêu đề...',
                  prefixIcon: Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey[100],
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
                child: Consumer<NoteProvider>(builder: (context, provider, _) {
              final notes = provider.notes
                  .where((n) =>
                      n.title.toLowerCase().contains(_query.toLowerCase()))
                  .toList();
              if (notes.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.note_alt,
                          size: 96, color: Colors.grey.withOpacity(0.4)),
                      SizedBox(height: 12),
                      Text('Bạn chưa có ghi chú nào, hãy tạo mới nhé!',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: MasonryGridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return Dismissible(
                      key: ValueKey(note.id),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (direction) async {
                        final res = await showDialog<bool>(
                            context: context,
                            builder: (c) => AlertDialog(
                                  title: Text('Xác nhận'),
                                  content: Text(
                                      'Bạn có chắc chắn muốn xóa ghi chú này không?'),
                                  actions: [
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.of(c).pop(false),
                                        child: Text('Hủy')),
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.of(c).pop(true),
                                        child: Text('OK')),
                                  ],
                                ));
                        if (res == true) {
                          await Provider.of<NoteProvider>(context,
                                  listen: false)
                              .delete(note.id);
                        }
                        return res == true;
                      },
                      background: Container(
                        padding: EdgeInsets.only(right: 16),
                        alignment: Alignment.centerRight,
                        decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(8)),
                        child: Icon(Icons.delete, color: Colors.white),
                      ),
                      child: GestureDetector(
                        onTap: () async {
                          await Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => EditScreen(note: note)));
                        },
                        child: Card(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    note.title.isEmpty
                                        ? '(Không có tiêu đề)'
                                        : note.title,
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                SizedBox(height: 8),
                                Text(note.content,
                                    style: TextStyle(color: Colors.grey[700]),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis),
                                SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.bottomRight,
                                  child: Text(
                                      DateFormat('dd/MM/yyyy HH:mm')
                                          .format(note.updatedAt),
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600])),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }))
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newId = DateTime.now().millisecondsSinceEpoch.toString();
          await Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => EditScreen(note: Note.empty(newId))));
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
