import 'dart:io';
import 'package:flutter/material.dart';

class LineTextEditor extends StatefulWidget {
  final String path;
  final void Function(int lineNumber, String text) onAddNoteAtLine;
  const LineTextEditor({
    super.key,
    required this.path,
    required this.onAddNoteAtLine,
  });

  @override
  State<LineTextEditor> createState() => LineTextEditorState();
}

class LineTextEditorState extends State<LineTextEditor> {
  final controller = TextEditingController();
  final scroll = ScrollController();
  bool dirty = false;
  double lineHeight = 20;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final txt = await File(widget.path).readAsString();
    setState(() => controller.text = txt);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final style = DefaultTextStyle.of(context).style.copyWith(fontSize: 14);
      final tp = TextPainter(
        text: TextSpan(text: 'A', style: style),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout();
      setState(() => lineHeight = tp.height * 1.4);
    });
  }

  Future<void> save() async {
    await File(widget.path).writeAsString(controller.text);
    setState(() => dirty = false);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('已儲存')));
  }

  int _lineCount() => '\n'.allMatches(controller.text).length + 1;

  int _charIndexAtLineStart(int line) {
    if (line <= 1) return 0;
    int idx = 0, current = 1;
    final text = controller.text;
    while (idx < text.length && current < line) {
      final nl = text.indexOf('\n', idx);
      if (nl == -1) return text.length;
      idx = nl + 1;
      current++;
    }
    return idx;
  }

  // 對外：捲到行
  void jumpToLine(int line) {
    final target = line.clamp(1, _lineCount());
    controller.selection = TextSelection.collapsed(
      offset: _charIndexAtLineStart(target),
    );
    final pixel = (target - 1) * lineHeight - 12;
    if (scroll.hasClients) {
      scroll.animateTo(
        pixel < 0 ? 0 : pixel,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
      );
    }
  }

  void _addNoteFromSelection() {
    final sel = controller.selection;
    String picked = '';
    if (sel.isValid && !sel.isCollapsed) {
      picked = controller.text.substring(sel.start, sel.end);
    }
    final c = TextEditingController(text: picked);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('加入註記/重點'),
        content: TextField(
          controller: c,
          maxLines: 6,
          decoration: const InputDecoration(hintText: '輸入或編輯重點文字'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              final t = c.text.trim();
              if (t.isNotEmpty) {
                final idx = controller.selection.isValid
                    ? controller.selection.start
                    : 0;
                final before = controller.text.substring(0, idx);
                final line = '\n'.allMatches(before).length + 1;
                widget.onAddNoteAtLine(line, t);
              }
              Navigator.pop(context);
            },
            child: const Text('加入'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(.4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Text(
                dirty ? '文字檔（未儲存）' : '文字檔',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              FilledButton.tonalIcon(
                onPressed: _addNoteFromSelection,
                icon: const Icon(Icons.highlight_alt),
                label: const Text('加入筆記'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: save,
                icon: const Icon(Icons.save_outlined),
                label: const Text('儲存'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: TextField(
            controller: controller,
            scrollController: scroll,
            onChanged: (_) => dirty = true,
            maxLines: null,
            expands: true,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(12),
            ),
          ),
        ),
      ],
    );
  }
}
