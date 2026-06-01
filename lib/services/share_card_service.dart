import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import '../models/calculation_result.dart';
import '../widgets/result_share_card.dart';

class ShareCardService {
  static final ScreenshotController _controller = ScreenshotController();

  static Future<void> shareResult({
    required BuildContext context,
    required CalculationResult result,
    required String modelName,
    required String printerName,
    required String currency,
  }) async {
    final bytes = await _controller.captureFromWidget(
      MediaQuery(
        data: const MediaQueryData(),
        child: ResultShareCard(
          result: result,
          modelName: modelName,
          printerName: printerName,
          currency: currency,
        ),
      ),
      pixelRatio: 3.0,
      context: context,
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/printprofit_share_${DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(bytes);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Calculated with PrintProfit — Know your costs. Price with confidence.',
    );
  }
}
