import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'models.dart';

class Repo {
  static final Repo _inst = Repo._();
  Repo._();
  factory Repo() => _inst;

  final List<Domain> _domains = [Domain('中醫')];
  final List<Topic> _topics = [Topic(domain: '中醫', name: '草藥')];
  final List<Doc> _docs = [];
  final List<NoteEntry> _notes = [];

  // ===== Domain =====
  List<Domain> listDomains() => List.unmodifiable(_domains);
  void addDomain(String name) => _domains.add(Domain(name));
  void removeDomain(String name) {
    _domains.removeWhere((d) => d.name == name);
    _topics.removeWhere((t) => t.domain == name);
    final dead = _docs.where((d) => d.domain == name).map((d) => d.id).toSet();
    _docs.removeWhere((d) => d.domain == name);
    _notes.removeWhere((n) => dead.contains(n.docId));
  }

  // ===== Topic =====
  List<Topic> listTopics(String domain) =>
      _topics.where((t) => t.domain == domain).toList();
  void addTopic(String domain, String name) =>
      _topics.add(Topic(domain: domain, name: name));
  void removeTopic(String domain, String name) {
    _topics.removeWhere((t) => t.domain == domain && t.name == name);
    final dead = _docs
        .where((d) => d.domain == domain && d.topic == name)
        .map((d) => d.id)
        .toSet();
    _docs.removeWhere((d) => d.domain == domain && d.topic == name);
    _notes.removeWhere((n) => dead.contains(n.docId));
  }

  // ===== Doc =====
  List<Doc> listDocs(String domain, String topic) =>
      _docs.where((d) => d.domain == domain && d.topic == topic).toList();

  Future<Doc> createInternalDoc(
    String domain,
    String topic,
    String fileName,
  ) async {
    final dir = await getApplicationDocumentsDirectory();
    final safe = '${domain}_$topic'.replaceAll(
      RegExp(r'[^\u4e00-\u9fa5\w\-]+'),
      '_',
    );
    final path = '${dir.path}/($safe)__($fileName)';
    final file = File(path);
    if (!await file.exists()) {
      await file.writeAsString('# $fileName\n\n在這裡開始你的筆記…');
    }
    final doc = Doc(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      domain: domain,
      topic: topic,
      name: fileName,
      path: path,
    );
    _docs.insert(0, doc);
    return doc;
  }

  void removeDoc(String docId) {
    _docs.removeWhere((d) => d.id == docId);
    _notes.removeWhere((n) => n.docId == docId);
  }

  // ===== Notes =====
  List<NoteEntry> listNotes(String docId) =>
      _notes.where((n) => n.docId == docId).toList();

  NoteEntry addLineNote(String docId, int line, String text) {
    final n = NoteEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      docId: docId,
      text: text,
      lineNumber: line,
    );
    _notes.insert(0, n);
    return n;
  }

  void removeNote(String noteId) => _notes.removeWhere((n) => n.id == noteId);
}
