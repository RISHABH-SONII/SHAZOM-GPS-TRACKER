import 'package:flutter/material.dart';

extension IntExtension on dynamic {
  int validate({dynamic value = 0.0}) {
    return this ?? value;
  }
  Widget get kh => SizedBox(
    height: this?.toDouble(),
  );
  Widget get kw => SizedBox(
    width: this?.toDouble(),
  );
}