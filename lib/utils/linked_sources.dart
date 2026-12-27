final RegExp _mark = RegExp(
  r'`[^`]*`|\s?\[(\d{1,2}(?:\s*,\s*\d{1,2})*)\](?!\()',
);

String linkedSources(String markdown, int count) {
  var isCode = false;
  return markdown
      .split('\n')
      .map((line) {
        if (line.trimLeft().startsWith('```')) isCode = !isCode;
        if (isCode) return line;
        return line.replaceAllMapped(_mark, (mark) => _linked(mark, count));
      })
      .join('\n');
}

String _linked(Match mark, int count) {
  final numbers = mark[1];
  if (numbers == null) return mark[0]!;
  return [
    for (final number
        in numbers.split(',').map((text) => int.parse(text.trim())))
      if (number > 0 && number <= count) ' [\\[$number\\]](source:$number)',
  ].join();
}

int? linkedSource(String? address) => address?.startsWith('source:') ?? false
    ? int.tryParse(address!.substring(7))
    : null;
