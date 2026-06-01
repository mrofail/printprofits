import 'package:hive_flutter/hive_flutter.dart';
import '../models/printer_profile.dart';
import '../models/filament_profile.dart';
import '../models/filament_slot.dart';
import '../models/platform_fee.dart';
import '../models/calculation_result.dart';
import '../models/print_job.dart';

Future<void> initHive() async {
  await Hive.initFlutter();

  // Registration order matters: embedded types must be registered before containers
  Hive.registerAdapter(PrinterProfileAdapter());
  Hive.registerAdapter(FilamentProfileAdapter());
  Hive.registerAdapter(FilamentSlotAdapter());
  Hive.registerAdapter(PlatformFeeAdapter());
  Hive.registerAdapter(CalculationResultAdapter());
  Hive.registerAdapter(PrintJobAdapter());

  await Hive.openBox<PrinterProfile>('printers');
  await Hive.openBox<FilamentProfile>('filaments');
  await Hive.openBox<PrintJob>('jobs');
  await Hive.openBox('settings');
}
