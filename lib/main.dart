import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'utils/hive_adapters.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Opens all Hive boxes before ProviderScope initializes —
  // providers access Hive.box() synchronously, so boxes must be open first.
  await initHive();
  runApp(const ProviderScope(child: PrintProfitApp()));
}
