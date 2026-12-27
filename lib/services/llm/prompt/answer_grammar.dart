const String _latin = r'A-Za-z\u00C0-\u017F';
const String _devanagari = r'\u0900-\u0963\u0966-\u097F';

const String _parts = r'''

heading ::= "\n\n## " title "\n\n"
title ::= letter{1,20} (" " part){1,11}
name ::= letter{1,20} (" " part){0,8}
part ::= letter{1,20} | [&'/-] | number
text ::= sentence (" " sentence){1,2}
list ::= "- " item ("\n- " item){1,5}
steps ::= "1. " item "\n2. " item "\n3. " item ("\n4. " item ("\n5. " item)?)?
item ::= "**" name ":** " sentence
sentence ::= letter sign{0,24} [,;:]? (" " word){2,60} [.!?\u0964]
word ::= term [,;:]? | "**" letter sign{0,24} (" " sign{1,24}){0,5} "**" [,;:]? | "`" [^`\n]+ "`" [,;:]? | "("? ("e.g." | "i.e.") | "vs." | "Rs." | "Dr." | [–—&=+]
term ::= start sign{0,24} ([0-9]{1,4} sign{0,9}){0,2} | [(~$€₹]{0,2} number (sign{1,9} number)? sign{0,9}
number ::= [0-9]{1,12} ([.,:/] [0-9]{1,9}){0,4}
''';

String answerGrammar(String root, {required bool isHindi}) {
  final letters = isHindi ? '$_latin$_devanagari' : _latin;
  return '$root$_parts'
      'letter ::= [$letters]\n'
      'first ::= [${isHindi ? _devanagari : ''}A-Z\u00C0-\u00DE0-9“"]\n'
      'start ::= [$letters(“"\'‘]\n'
      'sign ::= [$letters\'’"“”()%\$€₹/+&°=_<>–—-]\n';
}
