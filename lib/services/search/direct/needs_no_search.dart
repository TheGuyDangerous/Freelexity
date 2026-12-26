import 'simple_sum.dart';
import 'small_talk.dart';

bool needsNoSearch(String text) => isSmallTalk(text) || solveSum(text) != null;
