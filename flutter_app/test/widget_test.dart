import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:restful_api_lab/main.dart';
import 'package:restful_api_lab/services/api_service.dart';

void main() {
  testWidgets('RestfulApiLabApp loads and renders posts from MockClient',
      (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode([
          {
            'id': 1,
            'userId': 1,
            'title': 'Belajar REST API',
            'body': 'Penjelasan sederhana untuk pemula.',
          },
        ]),
        200,
      );
    });

    final api = ApiService(client: mockClient, useBackgroundIsolate: false);

    await tester.pumpWidget(RestfulApiLabApp(apiService: api));
    await tester.pumpAndSettle();

    expect(find.text('RESTful API Lab'), findsOneWidget);
    expect(find.text('Belajar REST API'), findsOneWidget);
    expect(find.text('Tambah Post'), findsOneWidget);
    expect(find.byIcon(Icons.terminal), findsOneWidget);
  });
}
