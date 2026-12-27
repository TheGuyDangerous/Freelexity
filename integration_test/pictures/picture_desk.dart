import 'package:http/http.dart' as http;

class PictureDesk {
  static final Uri _server = Uri.parse('http://127.0.0.1:52052');

  Future<List<String>> wantedScreens() async {
    final names = await ask('screens');
    return names.isEmpty ? [] : names.split(',');
  }

  Future<String> ask(String order, [List<Object> details = const []]) async {
    final answer = await http.get(
      _server.replace(pathSegments: [order, ...details.map((e) => '$e')]),
    );
    if (answer.statusCode == 200) return answer.body;
    throw StateError('$order ${details.join(' ')} failed');
  }
}
