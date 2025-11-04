import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/repo.dart';

class TopicScreen extends StatefulWidget {
  final String domain;
  const TopicScreen({super.key, required this.domain});

  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  final repo = Repo();

  void _addTopic() async {
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('新增細項（${widget.domain}）'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(hintText: '例如：草藥'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('新增'),
          ),
        ],
      ),
    );
    if (ok == true && c.text.trim().isNotEmpty) {
      setState(() => repo.addTopic(widget.domain, c.text.trim()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final topics = repo.listTopics(widget.domain);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_book),
          onPressed: () => context.go('/'),
        ),
        title: Text(widget.domain),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _addTopic),
        ],
      ),
      body: topics.isEmpty
          ? const Center(child: Text('還沒有細項，點右上角 + 新增'))
          : ListView.builder(
              itemCount: topics.length,
              itemBuilder: (_, i) {
                final t = topics[i];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.folder_open),
                    title: Text(t.name),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () =>
                          setState(() => repo.removeTopic(t.domain, t.name)),
                    ),
                    onTap: () => context.go(
                      '/topic/reader?domain=${Uri.encodeComponent(t.domain)}&topic=${Uri.encodeComponent(t.name)}',
                    ),
                  ),
                );
              },
            ),
    );
  }
}
