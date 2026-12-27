const int _comparedLetters = 5;

String firstLetters(String word) =>
    word.length > _comparedLetters ? word.substring(0, _comparedLetters) : word;
