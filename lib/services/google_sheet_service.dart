import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../utils/constants.dart';

class GoogleSheetService {
  /// Your Apps Script Web App URL (Deploy > Manage deployments).
  static const String scriptUrl =
      'https://script.google.com/macros/s/AKfycbwl34ChHC65892mnaLVT_vHCncYVJ8FcuFMaYnLui3fz7TfREWiX2io9_IdL4TkFBw6/exec';

  static Future<bool> saveGameResult({
    required String player,
    required int score,
    required int moves,
    required String time,
    required String mode,
    required String result,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(scriptUrl),
        body: {
          // Sheet (tab) name comes from constants.dart
          'sheet': AppConstants.sheetName,
          'player': player,
          'score': score.toString(),
          'moves': moves.toString(),
          'time': time,
          'mode': mode,
          'result': result,
        },
      ).timeout(const Duration(seconds: 20));

      debugPrint('Google Sheets status: ${response.statusCode}');
      debugPrint('Google Sheets response: ${response.body}');

      // Apps Script often answers a POST with a 302 redirect even though the
      // row was saved, so 302 is treated as success too.
      final okStatus = response.statusCode == 200 || response.statusCode == 302;
      final scriptError = response.body.contains('"status":"error"');
      return okStatus && !scriptError;
    } catch (e) {
      debugPrint('Google Sheets error: $e');
      return false;
    }
  }
}