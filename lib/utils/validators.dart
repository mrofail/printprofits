class Validators {
  static String? nonEmpty(String? v) {
    if (v == null || v.trim().isEmpty) return 'This field is required';
    return null;
  }

  static String? nonNegativeDouble(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final n = double.tryParse(v);
    if (n == null) return 'Enter a valid number';
    if (n < 0) return 'Must be 0 or greater';
    return null;
  }

  static String? positiveDouble(String? v) {
    final err = nonNegativeDouble(v);
    if (err != null) return err;
    if (double.parse(v!) <= 0) return 'Must be greater than 0';
    return null;
  }

  static String? nonNegativeInt(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final n = int.tryParse(v);
    if (n == null) return 'Enter a whole number';
    if (n < 0) return 'Must be 0 or greater';
    return null;
  }

  static String? positiveInt(String? v) {
    final err = nonNegativeInt(v);
    if (err != null) return err;
    if (int.parse(v!) <= 0) return 'Must be greater than 0';
    return null;
  }

  static String? percentRange(String? v) {
    final err = nonNegativeDouble(v);
    if (err != null) return err;
    if (double.parse(v!) > 100) return 'Max 100%';
    return null;
  }

  static String? hexColor(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final clean = v.replaceAll('#', '');
    if (!RegExp(r'^[0-9A-Fa-f]{6}$').hasMatch(clean)) {
      return 'Enter a valid hex color (e.g. FF6B35)';
    }
    return null;
  }

  static String? url(String? v) {
    if (v == null || v.trim().isEmpty) return null; // optional
    if (!v.startsWith('http://') && !v.startsWith('https://')) {
      return 'Enter a valid URL starting with https://';
    }
    return null;
  }
}
