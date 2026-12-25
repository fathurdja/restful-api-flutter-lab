import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/post.dart';

/// Pilihan sumber Mock API agar peserta lab bisa langsung mencoba tanpa backend
/// atau beralih ke Mock Server lokal (`mock-api/server.js`).
enum MockApiSource {
  jsonPlaceholder(
    label: 'JSONPlaceholder (Publik)',
    baseUrl: 'https://jsonplaceholder.typicode.com',
    note: 'Gratis & langsung jalan! POST/PUT/DELETE disimulasikan oleh server.',
  ),
  localDesktop(
    label: 'Local Mock API (Web/Desktop/iOS)',
    baseUrl: 'http://localhost:3000',
    note: 'Jalankan `node mock-api/server.js`. Data tersimpan di memori & log tampil live.',
  ),
  localAndroidEmulator(
    label: 'Local Mock API (Android Emulator)',
    baseUrl: 'http://10.0.2.2:3000',
    note: 'Khusus Android Emulator untuk mengakses `localhost:3000` di komputer host.',
  );

  const MockApiSource({
    required this.label,
    required this.baseUrl,
    required this.note,
  });

  final String label;
  final String baseUrl;
  final String note;
}

/// Exception khusus saat request REST API gagal.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() =>
      statusCode != null ? 'HTTP $statusCode: $message' : message;
}

/// Top-level function agar bisa dijalankan di background Isolate lewat `compute()`.
List<Post> parsePosts(String responseBody) {
  final decoded = jsonDecode(responseBody) as List<dynamic>;
  return decoded
      .cast<Map<String, dynamic>>()
      .map<Post>(Post.fromJson)
      .toList();
}

/// Service layer untuk melakukan operasi CRUD RESTful API (`GET`, `POST`, `PUT`, `DELETE`).
class ApiService {
  ApiService({
    http.Client? client,
    MockApiSource initialSource = MockApiSource.jsonPlaceholder,
    this.useBackgroundIsolate = true,
  })  : _client = client ?? http.Client(),
        _source = initialSource;

  final http.Client _client;
  final bool useBackgroundIsolate;
  MockApiSource _source;

  final List<HttpLogEntry> _logs = [];

  MockApiSource get source => _source;
  String get baseUrl => _source.baseUrl;
  List<HttpLogEntry> get logs => List.unmodifiable(_logs);

  void setSource(MockApiSource newSource) {
    _source = newSource;
  }

  void clearLogs() {
    _logs.clear();
  }

  static const Map<String, String> _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=UTF-8',
  };

  static const Duration _timeout = Duration(seconds: 12);

  void _recordLog({
    required String method,
    required Uri uri,
    required int statusCode,
    required int durationMs,
    required String body,
    bool isError = false,
  }) {
    final trimmed = body.length > 360 ? '${body.substring(0, 360)}...' : body;
    _logs.insert(
      0,
      HttpLogEntry(
        method: method,
        url: uri.toString(),
        statusCode: statusCode,
        durationMs: durationMs,
        timestamp: DateTime.now(),
        previewBody: trimmed,
        isError: isError,
      ),
    );
    if (_logs.length > 30) {
      _logs.removeLast();
    }
  }

  /// `GET /posts?_limit=<limit>`
  Future<List<Post>> fetchPosts({int limit = 15}) async {
    final uri = Uri.parse('$baseUrl/posts?_limit=$limit');
    final sw = Stopwatch()..start();

    try {
      final response = await _client.get(uri, headers: _headers).timeout(_timeout);
      sw.stop();

      final isOk = response.statusCode == 200;
      _recordLog(
        method: 'GET',
        uri: uri,
        statusCode: response.statusCode,
        durationMs: sw.elapsedMilliseconds,
        body: response.body,
        isError: !isOk,
      );

      if (isOk) {
        if (useBackgroundIsolate) {
          return await compute(parsePosts, response.body);
        }
        return parsePosts(response.body);
      }

      throw ApiException(
        'Gagal memuat daftar post',
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      sw.stop();
      _recordLog(
        method: 'GET',
        uri: uri,
        statusCode: 0,
        durationMs: sw.elapsedMilliseconds,
        body: e.toString(),
        isError: true,
      );
      throw ApiException('Tidak dapat terhubung ke server: $e');
    }
  }

  /// POST /posts
  Future<Post> createPost({
    required String title,
    required String body,
    int userId = 1,
  }) async {
    final uri = Uri.parse('$baseUrl/posts');
    final sw = Stopwatch()..start();
    final payload = jsonEncode({
      'userId': userId,
      'title': title,
      'body': body,
    });

    try {
      final response = await _client
          .post(uri, headers: _headers, body: payload)
          .timeout(_timeout);
      sw.stop();

      final isOk = response.statusCode == 201 || response.statusCode == 200;
      _recordLog(
        method: 'POST',
        uri: uri,
        statusCode: response.statusCode,
        durationMs: sw.elapsedMilliseconds,
        body: response.body,
        isError: !isOk,
      );

      if (isOk) {
        final jsonMap = jsonDecode(response.body) as Map<String, dynamic>;
        return Post.fromJson(jsonMap);
      }

      throw ApiException(
        'Gagal membuat post baru',
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      sw.stop();
      _recordLog(
        method: 'POST',
        uri: uri,
        statusCode: 0,
        durationMs: sw.elapsedMilliseconds,
        body: e.toString(),
        isError: true,
      );
      throw ApiException('Gagal mengirim data ke server: $e');
    }
  }

  /// PUT /posts/:id
  Future<Post> updatePost(Post post) async {
    final uri = Uri.parse('$baseUrl/posts/${post.id}');
    final sw = Stopwatch()..start();

    try {
      final response = await _client
          .put(uri, headers: _headers, body: jsonEncode(post.toJson()))
          .timeout(_timeout);
      sw.stop();

      final isOk = response.statusCode == 200;
      _recordLog(
        method: 'PUT',
        uri: uri,
        statusCode: response.statusCode,
        durationMs: sw.elapsedMilliseconds,
        body: response.body,
        isError: !isOk,
      );

      if (isOk) {
        final jsonMap = jsonDecode(response.body) as Map<String, dynamic>;
        return Post.fromJson(jsonMap);
      }

      throw ApiException(
        'Gagal memperbarui post #${post.id}',
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      sw.stop();
      _recordLog(
        method: 'PUT',
        uri: uri,
        statusCode: 0,
        durationMs: sw.elapsedMilliseconds,
        body: e.toString(),
        isError: true,
      );
      throw ApiException('Gagal menghubungi server saat update: $e');
    }
  }

  /// DELETE /posts/:id
  Future<void> deletePost(int id) async {
    final uri = Uri.parse('$baseUrl/posts/$id');
    final sw = Stopwatch()..start();

    try {
      final response =
          await _client.delete(uri, headers: _headers).timeout(_timeout);
      sw.stop();

      final isOk = response.statusCode == 200 || response.statusCode == 204;
      _recordLog(
        method: 'DELETE',
        uri: uri,
        statusCode: response.statusCode,
        durationMs: sw.elapsedMilliseconds,
        body: response.body.isEmpty ? '{"deleted": true}' : response.body,
        isError: !isOk,
      );

      if (!isOk) {
        throw ApiException(
          'Gagal menghapus post #$id',
          statusCode: response.statusCode,
        );
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      sw.stop();
      _recordLog(
        method: 'DELETE',
        uri: uri,
        statusCode: 0,
        durationMs: sw.elapsedMilliseconds,
        body: e.toString(),
        isError: true,
      );
      throw ApiException('Gagal menghubungi server saat hapus: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}
