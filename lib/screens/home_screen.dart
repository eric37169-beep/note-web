import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/repo.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final repo = Repo();

  void _addDomain() async {
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('新增主題'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(hintText: '例如：中醫'),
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
      setState(() => repo.addDomain(c.text.trim()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final domains = repo.listDomains();
    return Scaffold(
      appBar: AppBar(title: const Text('學習主題')),
      floatingActionButton: FloatingActionButton(
        onPressed: _addDomain,
        child: const Icon(Icons.add),
      ),
      body: domains.isEmpty
          ? const Center(child: Text('尚無主題，點右下角 + 新增'))
          : ListView.builder(
              itemCount: domains.length,
              itemBuilder: (_, i) {
                final d = domains[i];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.folder),
                    title: Text(d.name),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () =>
                          setState(() => repo.removeDomain(d.name)),
                    ),
                    onTap: () => context.go(
                      '/topic?domain=${Uri.encodeComponent(d.name)}',
                    ),
                  ),
                );
              },
            ),
    );
  }
}
