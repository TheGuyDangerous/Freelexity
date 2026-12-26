Object? chatCompletionContent(Object? response) {
  if (response case {
    'choices': [{'message': final Map<Object?, Object?> message}, ...],
  }) {
    return message['content'];
  }
  throw const FormatException('Not a chat completion');
}
