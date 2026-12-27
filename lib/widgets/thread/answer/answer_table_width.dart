import 'dart:math';

import 'package:material_ui/material_ui.dart';

const double _narrowestColumn = 104;
const double _scrollingColumn = 124;
const double _besideTheTable = 64;

TableColumnWidth answerTableWidth(BuildContext context, String markdown) {
  final rows = markdown.split('\n').where((line) => line.startsWith('|'));
  final columns = rows.fold(0, (most, row) => max(most, _cells(row)));
  final scaler = MediaQuery.textScalerOf(context);
  final space = MediaQuery.sizeOf(context).width - _besideTheTable;
  return columns * scaler.scale(_narrowestColumn) > space
      ? FixedColumnWidth(scaler.scale(_scrollingColumn))
      : const FlexColumnWidth();
}

int _cells(String row) => '|'.allMatches(row).length - 1;
