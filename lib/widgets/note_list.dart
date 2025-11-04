import 'package:flutter/material.dart';
import '../data/models.dart';

class NoteList extends StatelessWidget {
  final List<NoteEntry> notes;
  final void Function(NoteEntry)? onJump;
  final void Function(NoteEntry)? onDelete;
  final TextEditingController search;
  const NoteList({
    super.key,
    required this.notes,
    this.onJump,
    this.onDelete,
    required this.search,
  });

  List<NoteEntry> _filter(List<NoteEntry> all, String q) {
    final t = q.trim();
    if (t.isEmpty) return all;
    final L = t.toLowerCase();
    return all.where((n) => n.text.toLowerCase().contains(L)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filter(notes, search.text);
    if (filtered.isEmpty) {
      return const Center(child: Text('尚無筆記'));
    }
    return ListView.separated(
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final n = filtered[i];
        final subtitle = n.lineNumber != null
            ? 'L.${n.lineNumber}'
            : (n.pageIndex != null ? 'p.${n.pageIndex}' : null);
        return ListTile(
          leading: CircleAvatar(radius: 16, child: Text('N')),
          title: Text(n.text, maxLines: 3, overflow: TextOverflow.ellipsis),
          subtitle: subtitle != null ? Text(subtitle) : null,
          onTap: onJump != null ? () => onJump!(n) : null,
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete != null ? () => onDelete!(n) : null,
          ),
        );
      },
    );
  }
}
