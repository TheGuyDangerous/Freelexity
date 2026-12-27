# Contributing to Freelexity

First off, thank you for considering contributing to Freelexity! It's people like you that keep Open Source alive.

## Code of Conduct

By participating in this project, you are expected to uphold our Code of Conduct. Please report unacceptable behavior to sannidhyadubey@gmail.com.

## How Can I Contribute?

### Reporting Bugs

This section guides you through submitting a bug report for Freelexity. Following these guidelines helps maintainers and the community understand your report, reproduce the behavior, and find related reports.

- Use a clear and descriptive title for the issue to identify the problem.
- Describe the exact steps which reproduce the problem in as many details as possible.
- Provide specific examples to demonstrate the steps.

### Suggesting Enhancements

This section guides you through submitting an enhancement suggestion for Freelexity, including completely new features and minor improvements to existing functionality.

- Use a clear and descriptive title for the issue to identify the suggestion.
- Provide a step-by-step description of the suggested enhancement in as many details as possible.
- Provide specific examples to demonstrate the steps or point out the part of Freelexity where the enhancement could be implemented.
- Explain why this enhancement would be useful to most Freelexity users.

### Pull Requests

- Fill in the required template
- Do not include issue numbers in the PR title
- Include screenshots and animated GIFs in your pull request whenever possible.
- Follow the Flutter/Dart styleguides.
- End all files with a newline

### Translations

Freelexity is available in English, Spanish, French and Hindi. Its text lives in `lib/l10n`: `app_en.arb` is the template, with a description of every message for translators, and `app_es.arb`, `app_fr.arb` and `app_hi.arb` hold the translations. `flutter pub get` generates the `AppLocalizations` class from them.

- To add text, add the message and its `@` description to `app_en.arb`, translate it in the other ARB files, and read it with `context.l10n` in widgets or `L10n.current` outside them.
- To add a language, add an `app_<code>.arb` file with every message, `android/app/src/main/res/values-<code>/widget_strings.xml` for the home screen widgets, and `ios/Runner/<code>.lproj/InfoPlist.strings` for the iOS permission prompts; list the language under `CFBundleLocalizations` in `ios/Runner/Info.plist` and add the strings file to the `InfoPlist.strings` group in Xcode.
- `test/l10n/arb_parity_test.dart` checks that every language has every message with the same placeholders, and `test/l10n/hardcoded_strings_test.dart` that no widget shows a hard-coded string.

## Styleguides

### Git Commit Messages

- Use the present tense ("Add feature" not "Added feature")
- Limit the first line to 72 characters or less
- Reference issues and pull requests liberally after the first line

### Dart Styleguide

All Dart code must adhere to the official [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style).

Files have at most 100 lines (50 to 60 is better), `build` methods at most 50, one widget per file and no comments. `dart tool/check_structure.dart` checks this, also on every pull request.

### Liquid Glass on iOS

On iOS 26 and later the widgets in `lib/widgets/common/glass` show Apple's own controls. Each takes the widget for Android and older iOS as `fallback`. Icons in them are SF Symbols, listed in `GlassSymbols`.

Golden tests cannot show these controls, so take pictures on a simulator:

- `tool/pictures/build.sh` builds the app with sample data. It needs CocoaPods.
- `tool/pictures/take.sh <simulator id> <folder> [screen...]` starts the simulator, stores the pictures in dark, light and with large text, and shuts it down.
- `integration_test/pictures/screens/screens.dart` lists the screens.

### Documentation Styleguide

- Use [Markdown](https://daringfireball.net/projects/markdown).
- Reference methods and classes in markdown with the custom `{}` notation:
    - Reference classes with `{ClassName}`
    - Reference instance methods with `{ClassName.methodName}`
    - Reference class methods with `{ClassName.methodName}`

## Additional Notes

### Issue and Pull Request Labels

This section lists the labels we use to help us track and manage issues and pull requests.

* `bug` - Issues that are bugs.
* `enhancement` - Issues that are feature requests.
* `documentation` - Issues or pull requests related to documentation.
* `good first issue` - Good for newcomers.

## Questions?

Don't hesitate to contact the project maintainer if you have any questions or concerns.

Thank you for your interest in contributing to Freelexity!