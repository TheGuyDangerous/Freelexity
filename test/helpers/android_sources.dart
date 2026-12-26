import 'dart:io';

const androidMain = 'android/app/src/main';
const widgetSources = '$androidMain/kotlin/com/sannidhya/freelexity/widgets';

String readSource(String path) => File(path).readAsStringSync();

Map<String, String> kotlinConstants(String path) => {
  for (final match in RegExp(
    r'const val (\w+) = "([^"]*)"',
  ).allMatches(readSource(path)))
    match.group(1)!: match.group(2)!,
};

Set<String> layoutIds(String name) =>
    RegExp(r'android:id="@\+id/(\w+)"')
        .allMatches(readSource('$androidMain/res/layout/$name.xml'))
        .map((match) => match.group(1)!)
        .toSet();
