import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:restful_api_lab/models/post.dart';
import 'package:restful_api_lab/services/api_service.dart';

void main() {
  group('ApiService CRUD Operations', () {
    test('fetchPosts returns List<Post> on HTTP 200 and logs request', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/posts');
        return http.Response(
          jsonEncode([
            {'id': 1, 'userId': 1, 'title': 'Post 1', 'body': 'Body 1'},
            {'id': 2, 'userId': 1, 'title': 'Post 2', 'body': 'Body 2'},
          ]),
          200,
        );
      });

      final api = ApiService(client: mockClient, useBackgroundIsolate: false);
      final posts = await api.fetchPosts(limit: 2);

      expect(posts, hasLength(2));
      expect(posts.first.title, 'Post 1');
      expect(api.logs, hasLength(1));
      expect(api.logs.first.method, 'GET');
      expect(api.logs.first.statusCode, 200);
    });

    test('fetchPosts throws ApiException on HTTP 500', () async {
      final mockClient = MockClient(
        (_) async => http.Response('Internal Server Error', 500),
      );
      final api = ApiService(client: mockClient, useBackgroundIsolate: false);

      expect(
        () => api.fetchPosts(),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });

    test('createPost sends POST payload and parses HTTP 201 response', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        final sent = jsonDecode(request.body) as Map<String, dynamic>;
        expect(sent['title'], 'Catatan Baru');
        return http.Response(
          jsonEncode({
            'id': 101,
            'userId': 1,
            'title': sent['title'],
            'body': sent['body'],
          }),
          201,
        );
      });

      final api = ApiService(client: mockClient, useBackgroundIsolate: false);
      final created = await api.createPost(
        title: 'Catatan Baru',
        body: 'Halo dari Flutter',
      );

      expect(created.id, 101);
      expect(created.title, 'Catatan Baru');
      expect(api.logs.first.statusCode, 201);
    });

    test('updatePost sends PUT request and returns updated Post', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.path, '/posts/5');
        return http.Response(request.body, 200);
      });

      final api = ApiService(client: mockClient, useBackgroundIsolate: false);
      const target = Post(id: 5, userId: 1, title: 'Updated', body: 'New body');
      final updated = await api.updatePost(target);

      expect(updated, equals(target));
      expect(api.logs.first.method, 'PUT');
    });

    test('deletePost succeeds on HTTP 200', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'DELETE');
        expect(request.url.path, '/posts/5');
        return http.Response('{}', 200);
      });

      final api = ApiService(client: mockClient, useBackgroundIsolate: false);
      await api.deletePost(5);

      expect(api.logs.first.method, 'DELETE');
      expect(api.logs.first.statusCode, 200);
    });
  });
}
