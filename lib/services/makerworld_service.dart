import 'package:dio/dio.dart';

const String _kApiBase = 'https://printprofit-eta.vercel.app';

class MakerWorldData {
  /// Fields are nullable on purpose: when the API can't extract a value it
  /// returns null (never 0 / a placeholder), so the UI can leave the field
  /// empty and highlighted for manual entry instead of pricing on bad data.
  final String? modelName;
  final String? thumbnailUrl;
  final List<MakerWorldFilament> filaments;
  final int? printTimeMinutes;
  final double? totalWeightGrams;
  final int? colorCount;
  final bool supportRequired;
  final String? profileName;

  MakerWorldData({
    required this.modelName,
    required this.thumbnailUrl,
    required this.filaments,
    required this.printTimeMinutes,
    required this.totalWeightGrams,
    required this.colorCount,
    required this.supportRequired,
    required this.profileName,
  });

  factory MakerWorldData.fromJson(Map<String, dynamic> json) => MakerWorldData(
        modelName: json['modelName'] as String?,
        thumbnailUrl: json['thumbnailUrl'] as String?,
        filaments: (json['filaments'] as List<dynamic>? ?? [])
            .map((f) => MakerWorldFilament.fromJson(f as Map<String, dynamic>))
            .toList(),
        printTimeMinutes: (json['printTimeMinutes'] as num?)?.toInt(),
        totalWeightGrams: (json['totalWeightGrams'] as num?)?.toDouble(),
        colorCount: (json['colorCount'] as num?)?.toInt(),
        supportRequired: json['supportRequired'] as bool? ?? false,
        profileName: json['profileName'] as String?,
      );
}

class MakerWorldFilament {
  final String? material;
  final String? colorName;
  final String? colorHex;
  final double? weightGrams;

  MakerWorldFilament({
    required this.material,
    required this.colorName,
    required this.colorHex,
    required this.weightGrams,
  });

  factory MakerWorldFilament.fromJson(Map<String, dynamic> json) => MakerWorldFilament(
        material: json['material'] as String?,
        colorName: json['colorName'] as String?,
        colorHex: json['colorHex'] as String?,
        weightGrams: (json['weightGrams'] as num?)?.toDouble(),
      );
}

class ThingiverseData {
  final String modelName;
  final String thumbnailUrl;
  final String designer;
  final bool manualEntryRequired;

  ThingiverseData({
    required this.modelName,
    required this.thumbnailUrl,
    required this.designer,
    required this.manualEntryRequired,
  });

  factory ThingiverseData.fromJson(Map<String, dynamic> json) => ThingiverseData(
        modelName: json['modelName'] as String? ?? '',
        thumbnailUrl: json['thumbnailUrl'] as String? ?? '',
        designer: json['designer'] as String? ?? '',
        manualEntryRequired: json['manualEntryRequired'] as bool? ?? true,
      );
}

class MakerWorldService {
  final Dio _dio;

  MakerWorldService()
      : _dio = Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
        ));

  Future<MakerWorldData> fetchMakerWorld(String url) async {
    try {
      final response = await _dio.post(
        '$_kApiBase/api/makerworld-fetch',
        data: {'url': url},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
      return MakerWorldData.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final msg = _extractError(e);
      throw Exception('MakerWorld fetch failed: $msg');
    }
  }

  Future<ThingiverseData> fetchThingiverse(String url) async {
    try {
      final response = await _dio.post(
        '$_kApiBase/api/thingiverse-fetch',
        data: {'url': url},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
      return ThingiverseData.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final msg = _extractError(e);
      throw Exception('Thingiverse fetch failed: $msg');
    }
  }

  String _extractError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map && data['error'] != null) return data['error'].toString();
      return 'Server error ${e.response!.statusCode}';
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Request timed out. Check your internet connection.';
    }
    return e.message ?? 'Unknown network error';
  }
}
