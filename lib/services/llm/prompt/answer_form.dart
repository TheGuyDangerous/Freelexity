const String _section = r'''

section ::= heading (text ("\n\n" (list | steps))? | list | steps)''';

enum AnswerForm {
  fact(
    'Answer in one to three full sentences.',
    r'root ::= sentence (" " sentence){0,3}',
  ),
  comparison(
    'Say what the main difference is, compare both in a table with only a few '
        'words in each cell and explain when to choose which.',
    r'''
root ::= sentence (" " sentence)? "\n\n" table section{1,2}
section ::= heading (text | list)
table ::= "| | " cell " | " cell " |\n|---|---|---|" row{3,6}
row ::= "\n| **" name "** | " cell " | " cell " |"
cell ::= term (" " term){0,22}''',
  ),
  code(
    'Answer in one or two sentences. Then show the code and explain it in '
        'sections with short headings.',
    r'''
root ::= sentence (" " sentence)? "\n\n" code section{1,2}
section ::= heading text ("\n\n" (list | code))?
code ::= "```" [a-z]+ "\n" ([^`\n]* "\n"){1,12} "```"''',
  ),
  explanation(
    'Answer in one or two sentences. Then go through it point by point and '
        'explain how and why in sections with short headings.',
    r'root ::= sentence (" " sentence)? '
        r'("\n\n" (list | steps) topic{1,2} | section{2,3})'
        '\ntopic ::= heading text$_section',
  ),
  continuation(
    'Write only what is still missing, starting with the next sentence.',
    'root ::= (text | list | steps) section{0,2}$_section',
  );

  final String task;
  final String grammar;

  const AnswerForm(this.task, this.grammar);
}
