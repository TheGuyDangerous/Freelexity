/// How long the app waits for an answer before it gives up. Requests have no
/// limit of their own, so on a dropped connection they would never end.
library;

/// One web page of a search. The answer waits for the slowest page, so a page
/// that misses this is left out.
const Duration pageTimeout = Duration(seconds: 8);

/// One request to a search provider.
const Duration searchTimeout = Duration(seconds: 15);

/// One request to Groq, for text or for a voice recording.
const Duration groqTimeout = Duration(seconds: 30);
