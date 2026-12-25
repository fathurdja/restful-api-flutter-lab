import 'package:material_ui/material_ui.dart';
import 'screens/post_list_screen.dart';
import 'services/api_service.dart';

void main() {
  runApp(const RestfulApiLabApp());
}

class RestfulApiLabApp extends StatelessWidget {
  const RestfulApiLabApp({super.key, this.apiService});

  final ApiService? apiService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RESTful API Lab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF027DFD),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF38BDF8),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: PostListScreen(apiService: apiService),
    );
  }
}
