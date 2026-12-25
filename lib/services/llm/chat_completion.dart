/// The content of the first choice in a decoded OpenAI-style chat
/// completion, `choices[0].message.content`, as Groq answers it.
///
/// Returns null when the message has no content, and the content as it is
/// when it is not a string, so each caller decides what an odd reply
/// means. Throws a [FormatException] when [response] has no first choice
/// with a message.
Object? chatCompletionContent(Object? response) {
  if (response
      case {
        'choices': [{'message': final Map<Object?, Object?> message}, ...]
      }) {
    return message['content'];
  }
  throw const FormatException('Not a chat completion');
}
