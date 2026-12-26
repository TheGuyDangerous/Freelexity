const checkAddress = 'https://www.google.com/sorry/index?continue=x';

Map<String, Object> googlePage({
  String address = 'https://www.google.com/search?q=x',
  String state = 'complete',
  bool isNew = false,
  int links = 0,
  bool hasSearchPage = true,
  List<Map<String, Object>> results = const [],
}) => {
  'address': address,
  'state': state,
  'isNew': isNew,
  'links': links,
  'hasSearchPage': hasSearchPage,
  'results': results,
};

Map<String, Object> resultsPage([int count = 5]) =>
    googlePage(results: [for (var i = 1; i <= count; i++) hiddenRow(i)]);

Map<String, Object> checkPage({bool isNew = false}) =>
    googlePage(address: checkAddress, isNew: isNew, hasSearchPage: false);

final waitingPage = googlePage(hasSearchPage: false);

Map<String, Object> hiddenRow(int i, {List<String>? site}) => {
  'title': 'Result $i',
  'url': 'https://www.google.com/goto?url=$i',
  'hidden': true,
  'site': site ?? ['Site $i', 'https://www.site$i.example › page'],
  'snippet': 'Snippet $i',
};

const shownRow = <String, Object>{
  'title': 'Flutter',
  'url': 'https://www.flutter.dev/docs',
  'hidden': false,
  'site': ['Flutter', 'https://flutter.dev'],
  'snippet': 'Build apps.',
};
