import 'package:flutter_test/flutter_test.dart';
import 'package:restful_api_lab/models/post.dart';

void main() {
  group('Post JSON Serialization', () {
    test('fromJson parses valid JSON map accurately', () {
      final json = {
        'id': 1,
        'userId': 7,
        'title': 'Belajar REST API',
        'body': 'Menggunakan Flutter dan package http.',
      };

      final post = Post.fromJson(json);

      expect(post.id, 1);
      expect(post.userId, 7);
      expect(post.title, 'Belajar REST API');
      expect(post.body, 'Menggunakan Flutter dan package http.');
    });

    test('toJson serializes Post back to expected JSON map', () {
      const post = Post(
        id: 10,
        userId: 2,
        title: 'Mock API',
        body: 'Cepat dan mudah dipahami.',
      );

      expect(post.toJson(), {
        'id': 10,
        'userId': 2,
        'title': 'Mock API',
        'body': 'Cepat dan mudah dipahami.',
      });
    });

    test('copyWith updates only specified fields', () {
      const original = Post(id: 1, userId: 1, title: 'Lama', body: 'Isi lama');
      final updated = original.copyWith(title: 'Baru');

      expect(updated.id, 1);
      expect(updated.title, 'Baru');
      expect(updated.body, 'Isi lama');
    });
  });
}
