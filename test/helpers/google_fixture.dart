import 'dart:io';

String fixture(String name) =>
    File('test/fixtures/google/$name').readAsStringSync();
