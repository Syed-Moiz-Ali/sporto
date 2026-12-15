import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'test_fonts.dart';

/// Global test harness: every widget test in referee_app pumps with real
/// Quicksand glyphs instead of Ahem fallback blocks.
///
/// The Flutter test runner picks up this file automatically (same directory
/// convention as `flutter_test_config.dart` at `test/` root) and runs
/// [testExecutable] instead of the default. Font loading is test-only setup;
/// app behavior, routes, theme roles, Semantics and 44px targets are
/// untouched.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadTestFonts();
  await testMain();
}
