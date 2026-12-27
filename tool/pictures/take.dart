import 'dart:io';

import 'finger.dart';
import 'picture_server.dart';
import 'simulator.dart';

Future<void> main(List<String> arguments) async {
  final [device, folder, ...screens] = arguments;
  await Directory(folder).create(recursive: true);
  final simulator = Simulator(device);
  final finger = Finger(device);
  final server = PictureServer(simulator, finger, folder, screens);
  try {
    await server.start();
    await simulator.startApp();
    await server.finished;
  } catch (error) {
    stderr.writeln(error);
    exitCode = 1;
  }
  await finger.lift();
  await server.close();
}
