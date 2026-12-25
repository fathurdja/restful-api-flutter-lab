/// Model data untuk entitas Post dari RESTful Mock API.
///
/// Mendukung JSONPlaceholder (`https://jsonplaceholder.typicode.com/posts`)
/// dan Local Mock API Server (`mock-api/server.js`).
class Post {
  final int id;
  final int userId;
  final String title;
  final String body;

  const Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  /// Mengubah Map JSON dari respons server menjadi objek [Post] yang type-safe.
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt() ?? 1,
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
    );
  }

  /// Mengubah objek [Post] menjadi Map JSON untuk dikirim lewat POST / PUT.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
    };
  }

  Post copyWith({
    int? id,
    int? userId,
    String? title,
    String? body,
  }) {
    return Post(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Post &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          title == other.title &&
          body == other.body;

  @override
  int get hashCode => Object.hash(id, userId, title, body);
}

/// Catatan aktivitas HTTP untuk ditampilkan pada HTTP Inspector di dalam aplikasi.
class HttpLogEntry {
  final String method;
  final String url;
  final int statusCode;
  final int durationMs;
  final DateTime timestamp;
  final String previewBody;
  final bool isError;

  const HttpLogEntry({
    required this.method,
    required this.url,
    required this.statusCode,
    required this.durationMs,
    required this.timestamp,
    required this.previewBody,
    this.isError = false,
  });
}
