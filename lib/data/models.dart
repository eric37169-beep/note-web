class Domain {
  final String name;
  Domain(this.name);
}

class Topic {
  final String domain; // 所屬主題
  final String name;
  Topic({required this.domain, required this.name});
}

class Doc {
  final String id;
  final String domain;
  final String topic;
  final String name; // 顯示名稱
  final String path; // 文字檔實際路徑
  Doc({
    required this.id,
    required this.domain,
    required this.topic,
    required this.name,
    required this.path,
  });
}

class NoteEntry {
  final String id;
  final String docId;
  final String text;
  final int? lineNumber; // 文字用行號（1-based）
  final int? pageIndex; // 未來 PDF 用頁碼（1-based）
  NoteEntry({
    required this.id,
    required this.docId,
    required this.text,
    this.lineNumber,
    this.pageIndex,
  });

  NoteEntry copyWith({String? text}) => NoteEntry(
    id: id,
    docId: docId,
    text: text ?? this.text,
    lineNumber: lineNumber,
    pageIndex: pageIndex,
  );
}
