import 'package:flutter/material.dart';

extension ListSlices<T> on List<T> {
  List<List<T>> slices(int size) {
    final result = <List<T>>[];
    for (int i = 0; i < length; i += size) {
      result.add(sublist(i, (i + size).clamp(0, length)));
    }
    return result;
  }
}

extension PaddedWidget on Widget {
  Widget paddedV(double v) => Padding(padding: EdgeInsets.symmetric(vertical: v), child: this);
}
