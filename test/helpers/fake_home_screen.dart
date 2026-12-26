import 'package:flutter/widgets.dart';
import 'package:freelexity/screens/home/home_screen.dart';
import 'package:freelexity/screens/home/home_screen_state.dart';

class FakeHomeScreen extends HomeScreen {
  const FakeHomeScreen({super.key, required this.child});

  final Widget child;

  @override
  FakeHomeScreenState createState() => FakeHomeScreenState();
}

class FakeHomeScreenState extends HomeScreenState {
  final requestedTabs = <int>[];

  @override
  void setCurrentIndex(int index) => requestedTabs.add(index);

  @override
  Widget build(BuildContext context) => (widget as FakeHomeScreen).child;
}
