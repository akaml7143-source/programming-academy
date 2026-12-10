import 'package:flutter/foundation.dart';

/// Persisted language preference for the Academy interface.
final ValueNotifier<bool> academyEnglish = ValueNotifier<bool>(false);

String academyText(String arabic, String english) =>
    academyEnglish.value ? english : arabic;
