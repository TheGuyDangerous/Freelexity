Object? chatCompletionContent(Object? response) {
  if (response case {
    'choices': [{'message': final Map<Object?, Object?> message}, ...],
  }) {
    return message['content'];
  }
  throw const FormatException('Not a chat completion');
}

bool isCutOffCompletion(Object? response) => switch (response) {
  {'choices': [{'finish_reason': 'length'}, ...]} => true,
  _ => false,
};
