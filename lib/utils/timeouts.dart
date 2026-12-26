import 'dart:async';
import 'dart:math';

const Duration pageTimeout = Duration(seconds: 8);

const Duration searchTimeout = Duration(seconds: 15);

const Duration groqTimeout = Duration(seconds: 30);

Duration retryDelay(int attempt) => Duration(seconds: pow(2, attempt).toInt());

Future<T> withTimeLimit<T>(
  Duration limit,
  Future<T> Function(bool Function() isOver) work,
) {
  var over = false;
  return work(() => over).timeout(
    limit,
    onTimeout: () {
      over = true;
      throw TimeoutException('No answer in time', limit);
    },
  );
}
