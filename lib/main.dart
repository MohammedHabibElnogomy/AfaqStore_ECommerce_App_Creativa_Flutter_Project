// lib/main.dart
import 'package:flutter/material.dart';
import 'app/app.dart';
import 'core/utils/shared_prefs_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SharedPreferences
  final prefsHelper = await SharedPrefsHelper.init();

  runApp(StoreHubApp(prefsHelper: prefsHelper));
}
