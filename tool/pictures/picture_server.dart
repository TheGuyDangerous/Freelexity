import 'dart:async';
import 'dart:io';

import 'finger.dart';
import 'simulator.dart';

class PictureServer {
  static const int port = 52052;
  static const Duration _longestSilence = Duration(minutes: 2);

  final Simulator _simulator;
  final Finger _finger;
  final String _folder;
  final List<String> _screens;
  final StreamController<void> _orders = StreamController<void>();
  late final HttpServer _server;

  PictureServer(this._simulator, this._finger, this._folder, this._screens);

  Future<void> get finished =>
      _orders.stream.timeout(_longestSilence).drain<void>();

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
    _server.listen(_answer);
  }

  Future<void> close() => _server.close(force: true);

  Future<void> _answer(HttpRequest request) async {
    final response = request.response;
    final [order, ...details] = request.uri.pathSegments;
    _orders.add(null);
    try {
      switch (order) {
        case 'screens':
          response.write(_screens.join(','));
        case 'picture':
          stdout.writeln(details.first);
          await _simulator.takePicture('$_folder/${details.first}.png');
        case 'text-size':
          await _simulator.setTextSize(details.first);
        case 'touch':
          await _finger.touch(details.join(' '));
        case 'next-touch':
          response.write(await _finger.next());
        case 'problem':
          stderr.writeln(details.first);
          exitCode = 1;
        case 'finished':
          await _orders.close();
        default:
          response.statusCode = HttpStatus.notFound;
      }
    } catch (error) {
      stderr.writeln('${request.uri}: $error');
      response.statusCode = HttpStatus.internalServerError;
    }
    await response.close();
  }
}
