enum ModelSource { makerWorld, thingiverse, unknown }

class UrlParser {
  static ModelSource detectSource(String url) {
    if (url.contains('makerworld.com')) return ModelSource.makerWorld;
    if (url.contains('thingiverse.com')) return ModelSource.thingiverse;
    return ModelSource.unknown;
  }

  static String? extractMakerWorldId(String url) {
    // Handles all share formats: optional /xx/ language prefix, query strings,
    // and #fragments. \d+ stops before ? / # naturally.
    //   makerworld.com/models/2810583
    //   makerworld.com/models/2810583?appSharePlatform=copy
    //   makerworld.com/en/models/2810583
    //   makerworld.com/en/models/2810583#profileId-XXXX
    final match =
        RegExp(r'makerworld\.com/(?:[a-z]{2}/)?models/(\d+)').firstMatch(url);
    return match?.group(1);
  }

  static String? extractThingiverseId(String url) {
    final match = RegExp(r'thingiverse\.com/thing:(\d+)').firstMatch(url);
    return match?.group(1);
  }

  static bool isMakerWorldUrl(String url) =>
      extractMakerWorldId(url) != null;

  static bool isThingiverseUrl(String url) =>
      extractThingiverseId(url) != null;
}
