// ignore: unused_import
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/models.dart';
import '../data/repo.dart';
import '../widgets/text_editor.dart';
import '../widgets/note_list.dart';

class ReaderScreen extends StatefulWidget {
  final String domain;
  final String topic;
  final String? docId;
  const ReaderScreen({
    super.key,
    required this.domain,
    required this.topic,
    this.docId,
  });

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final repo = Repo();

  Doc? current;
  bool notesOpen = true;
  final double notesWidth = 320;
  final search = TextEditingController();
  final editorKey = GlobalKey<LineTextEditorState>();

  @override
  void initState() {
    super.initState();
    _ensureDoc();
  }

  void _ensureDoc() {
    final docs = repo.listDocs(widget.domain, widget.topic);

    if (widget.docId != null) {
      Doc? found;
      for (final d in docs) {
        if (d.id == widget.docId) {
          found = d;
          break;
        }
      }
      current = found ?? (docs.isNotEmpty ? docs.first : null);
    } else {
      current = docs.isNotEmpty ? docs.first : null;
    }

    setState(() {});
  }

  Future<void> _newInternalDoc() async {
    final c = TextEditingController(text: '我的筆記.md');
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('新建內建文件'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(hintText: '檔名，例如：我的筆記.md'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('建立'),
          ),
        ],
      ),
    );
    if (ok == true && c.text.trim().isNotEmpty) {
      final doc = await repo.createInternalDoc(
        widget.domain,
        widget.topic,
        c.text.trim(),
      );
      setState(() => current = doc);
    }
  }

  void _removeCurrentDoc() async {
    if (current == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('刪除文件'),
        content: Text('確定刪除「${current!.name}」？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('刪除'),
          ),
        ],
      ),
    );
    if (ok == true) {
      repo.removeDoc(current!.id);
      final docs = repo.listDocs(widget.domain, widget.topic);
      setState(() => current = docs.isNotEmpty ? docs.first : null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final docs = repo.listDocs(widget.domain, widget.topic);
    final notes = current == null ? <NoteEntry>[] : repo.listNotes(current!.id);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.domain} › ${widget.topic}'),
        actions: [
          IconButton(
            tooltip: '切換筆記面板',
            icon: Icon(notesOpen ? Icons.chevron_right : Icons.chevron_left),
            onPressed: () => setState(() => notesOpen = !notesOpen),
          ),
          IconButton(
            tooltip: '新建內建文件',
            icon: const Icon(Icons.note_add),
            onPressed: _newInternalDoc,
          ),
          if (current != null)
            IconButton(
              tooltip: '刪除此文件',
              icon: const Icon(Icons.delete_outline),
              onPressed: _removeCurrentDoc,
            ),
        ],
      ),

      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.home_outlined),
                title: const Text('回首頁'),
                onTap: () => context.go('/'),
              ),
              const Divider(),
              ListTile(
                title: const Text(
                  '切換細項',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(widget.topic),
              ),
              const Divider(),
              const ListTile(
                title: Text(
                  '此細項的文件',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(
                child: docs.isEmpty
                    ? const Center(child: Text('尚無文件'))
                    : ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (_, i) {
                          final d = docs[i];
                          final selected = current?.id == d.id;
                          return ListTile(
                            leading: const Icon(Icons.description),
                            title: Text(
                              d.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            selected: selected,
                            onTap: () {
                              setState(() => current = d);
                              Navigator.pop(context);
                            },
                            trailing: Text(
                              '${repo.listNotes(d.id).length}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),

      body: Stack(
        children: [
          // 左：文件區
          Positioned.fill(
            right: 0,
            child: current == null
                ? const Center(child: Text('尚未選擇文件。請開啟左上抽屜或點右上新增。'))
                : LineTextEditor(
                    key: editorKey,
                    path: current!.path,
                    onAddNoteAtLine: (line, text) {
                      repo.addLineNote(current!.id, line, text);
                      setState(() {});
                    },
                  ),
          ),

          // 右：滑出筆記
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            top: 0,
            bottom: 0,
            right: notesOpen ? 0 : -(notesWidth - 28),
            width: notesWidth,
            child: Material(
              elevation: 8,
              color: Theme.of(context).colorScheme.surface,
              child: Column(
                children: [
                  Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceVariant.withOpacity(.5),
                      border: Border(
                        left: BorderSide(color: Theme.of(context).dividerColor),
                        bottom: BorderSide(
                          color: Theme.of(context).dividerColor,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => notesOpen = !notesOpen),
                          child: Icon(
                            notesOpen
                                ? Icons.chevron_right
                                : Icons.chevron_left,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          '筆記',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                    child: TextField(
                      controller: search,
                      decoration: const InputDecoration(
                        hintText: '搜尋筆記',
                        prefixIcon: Icon(Icons.search),
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Divider(height: 1),
                  Expanded(
                    child: NoteList(
                      notes: notes,
                      search: search,
                      onJump: (n) {
                        if (n.lineNumber != null) {
                          editorKey.currentState?.jumpToLine(n.lineNumber!);
                        }
                        // PDF 頁碼跳轉留待 Phase 2
                      },
                      onDelete: (n) {
                        repo.removeNote(n.id);
                        setState(() {});
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
