final RegExp _reasoning = RegExp(
  r'<think>.*?(</think>|$)',
  dotAll: true,
  caseSensitive: false,
);

String cleanReply(String reply) => reply.replaceAll(_reasoning, '').trim();
