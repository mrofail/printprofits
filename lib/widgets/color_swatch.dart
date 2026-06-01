import 'package:flutter/material.dart';

/// A circular color indicator rendered from a hex string.
/// Named FilamentColorSwatch to avoid collision with Flutter's built-in ColorSwatch<T>.
class FilamentColorSwatch extends StatelessWidget {
  final String colorHex;
  final double size;
  final bool withBorder;

  const FilamentColorSwatch({
    super.key,
    required this.colorHex,
    this.size = 20,
    this.withBorder = true,
  });

  Color _hexToColor(String hex) {
    final h = hex.replaceAll('#', '');
    if (h.length == 6) {
      return Color(int.parse('FF$h', radix: 16));
    }
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _hexToColor(colorHex),
        shape: BoxShape.circle,
        border: withBorder
            ? Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1.5,
              )
            : null,
      ),
    );
  }
}
