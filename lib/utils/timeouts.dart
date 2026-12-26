/// How long the app waits for an answer before it gives up. Requests have no
/// limit of their own, so on a dropped connection they would never end.
library;

import 'dart:async';

/// One web page of a search. The answer waits for the slowest page, so a page
/// that misses this is left out.
const Duration pageTimeout = Duration(seconds: 8);

/// One search at a search provider, with its retries and the waits between
/// them.
const Duration searchTimeout = Duration(seconds: 15);

/// One request to Groq, for text or for a voice recording.
const Duration groqTimeout = Duration(seconds: 30);

/// Runs [work], which may send several requests, for at most [limit]. After
/// that this throws a [TimeoutException].
///
/// Work that was given up goes on by itself, so it has to ask `isOver` before
/// it sends another request.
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
