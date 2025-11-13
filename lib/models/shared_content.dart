class SharedContent {
  final String id;
  final String title;
  final String content;
  final String authorId;
  final String authorName;
  final DateTime dateCreated;
  final String? imageUrl;
  final String category;

  SharedContent({
    required this.id,
    required this.title,
    required this.content,
    required this.authorId,
    required this.authorName,
    required this.dateCreated,
    this.imageUrl,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'authorId': authorId,
      'authorName': authorName,
      'dateCreated': dateCreated.toIso8601String(),
      'imageUrl': imageUrl,
      'category': category,
    };
  }

  factory SharedContent.fromMap(Map<String, dynamic> map, String id) {
    return SharedContent(
      id: id,
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      dateCreated: DateTime.parse(map['dateCreated']),
      imageUrl: map['imageUrl'],
      category: map['category'] ?? '',
    );
  }
}
