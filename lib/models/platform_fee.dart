import 'package:hive_flutter/hive_flutter.dart';

part 'platform_fee.g.dart';

@HiveType(typeId: 3)
class PlatformFee {
  @HiveField(0)
  String platform;

  @HiveField(1)
  double percentFee;

  @HiveField(2)
  double flatFee;

  @HiveField(3)
  double listingFee;

  PlatformFee({
    required this.platform,
    required this.percentFee,
    this.flatFee = 0,
    this.listingFee = 0,
  });

  PlatformFee copyWith({
    String? platform,
    double? percentFee,
    double? flatFee,
    double? listingFee,
  }) {
    return PlatformFee(
      platform: platform ?? this.platform,
      percentFee: percentFee ?? this.percentFee,
      flatFee: flatFee ?? this.flatFee,
      listingFee: listingFee ?? this.listingFee,
    );
  }

  static List<PlatformFee> defaults() => [
        PlatformFee(platform: 'Etsy', percentFee: 6.5, flatFee: 0.20, listingFee: 0.20),
        PlatformFee(platform: 'eBay', percentFee: 13.25, flatFee: 0.30),
        PlatformFee(platform: 'Facebook', percentFee: 5.0, flatFee: 0.40),
        PlatformFee(platform: 'Local', percentFee: 0, flatFee: 0),
      ];

  String get feeDescription {
    final parts = <String>[];
    if (percentFee > 0) parts.add('${percentFee.toStringAsFixed(1)}%');
    if (flatFee > 0) parts.add('+\$${flatFee.toStringAsFixed(2)}');
    if (listingFee > 0) parts.add('\$${listingFee.toStringAsFixed(2)} listing');
    return parts.isEmpty ? 'Free' : parts.join(' ');
  }
}
