import 'package:flutter/widgets.dart';
import 'package:freelexity/screens/home/home_screen.dart';

/// A [HomeScreen] that shows [child] instead of the real tabs, so widgets that
/// look up [HomeScreenState] can be tested without the search, library and
/// settings screens and their plugins.
class FakeHomeScreen extends HomeScreen {
  const FakeHomeScreen({super.key, required this.child});

  final Widget child;

  @override
  FakeHomeScreenState createState() => FakeHomeScreenState();
}

class FakeHomeScreenState extends HomeScreenState {
  /// Every tab index passed to [setCurrentIndex], in order.
  final requestedTabs = <int>[];

  @override
  void setCurrentIndex(int index) => requestedTabs.add(index);

  @override
  Widget build(BuildContext context) => (widget as FakeHomeScreen).child;
}
