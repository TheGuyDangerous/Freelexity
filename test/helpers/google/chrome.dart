import 'dart:convert';
import 'dart:io';

import 'package:html/parser.dart' as html_parser;

final String? chrome = [
  '/usr/bin/google-chrome',
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
].where((path) => File(path).existsSync()).firstOrNull;

Future<Map<String, dynamic>> readInChrome(String page, String script) async {
  final folder = await Directory.systemTemp.createTemp('google_page');
  try {
    final html = File('test/fixtures/google/$page.html').readAsStringSync();
    final reader = File('assets/google/$script.js').readAsStringSync().trim();
    final file = File('${folder.path}/page.html')
      ..writeAsStringSync(
        '<base href="https://www.google.com/search">$html'
        '<pre id="reply"></pre><script> '
        'document.querySelector("#reply").textContent = $reader;</script>',
      );
    final result = await Process.run(chrome!, [
      '--headless=new',
      '--no-sandbox',
      '--disable-gpu',
      '--host-resolver-rules=MAP * ~NOTFOUND',
      '--user-data-dir=${folder.path}/profile',
      '--dump-dom',
      file.uri.toString(),
    ], stdoutEncoding: utf8);
    final reply = html_parser
        .parse(result.stdout as String)
        .querySelector('#reply');
    return jsonDecode(reply!.text) as Map<String, dynamic>;
  } finally {
    await folder.delete(recursive: true);
  }
}
