// Reproduction test: pumps the real CalculatorScreen and asserts the core
// form widgets render without a build/layout exception.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:printprofit/models/printer_profile.dart';
import 'package:printprofit/models/filament_profile.dart';
import 'package:printprofit/models/filament_slot.dart';
import 'package:printprofit/models/platform_fee.dart';
import 'package:printprofit/models/calculation_result.dart';
import 'package:printprofit/models/print_job.dart';
import 'package:printprofit/screens/calculator/calculator_screen.dart';
import 'package:printprofit/utils/url_parser.dart';

void main() {
  setUpAll(() async {
    final dir = Directory.systemTemp.createTempSync('pp_hive');
    Hive.init(dir.path);
    void reg<T>(int id, TypeAdapter<T> a) {
      if (!Hive.isAdapterRegistered(id)) Hive.registerAdapter(a);
    }

    reg(0, PrinterProfileAdapter());
    reg(1, FilamentProfileAdapter());
    reg(2, FilamentSlotAdapter());
    reg(3, PlatformFeeAdapter());
    reg(4, CalculationResultAdapter());
    reg(5, PrintJobAdapter());

    await Hive.openBox<PrinterProfile>('printers');
    await Hive.openBox<FilamentProfile>('filaments');
    await Hive.openBox<PrintJob>('jobs');
    await Hive.openBox('settings');
  });

  testWidgets('CalculatorScreen renders the core form', (tester) async {
    // Tall surface so the whole scrollable form lays out (ListView only
    // inflates visible children otherwise).
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(home: CalculatorScreen()),
    ));
    await tester.pump(); // run the postFrame _syncFromState
    await tester.pump(const Duration(milliseconds: 50));

    // The regression guard: the layout crash produced dozens of exceptions.
    expect(tester.takeException(), isNull);

    // Primary (zero-typing) flow visible: paste link, printer, margin, calc.
    expect(find.text('Printer'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('Manual entry / adjust'), findsOneWidget);
    // Manual fields are collapsed by default.
    expect(find.text('Hours'), findsNothing);

    // Expanding the manual section renders the filament dropdown (the widget
    // that previously crashed layout) — must stay exception-free.
    await tester.tap(find.text('Manual entry / adjust'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Hours'), findsOneWidget);
    expect(find.text('Filament'), findsWidgets);
  });

  test('extractMakerWorldId handles every share URL format', () {
    const urls = [
      'https://makerworld.com/models/2810583',
      'https://makerworld.com/models/2810583?appSharePlatform=copy',
      'https://makerworld.com/en/models/2810583',
      'https://makerworld.com/en/models/2810583#profileId-3128225',
    ];
    for (final u in urls) {
      expect(UrlParser.extractMakerWorldId(u), '2810583', reason: u);
      expect(UrlParser.isMakerWorldUrl(u), isTrue, reason: u);
    }
  });
}
