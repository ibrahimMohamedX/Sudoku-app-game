extension StringExtensions on String? {
  bool get isNullOrEmpty => this == null || this!.isEmpty;

  bool get isNotNullOrEmpty => this != null && this!.isNotEmpty;

  String? capitalize() {
    final value = this;
    if (value == null || value.isEmpty) {
      return value;
    }
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }

  int? toIntOrNull() {
    final value = this;
    if (value == null) {
      return null;
    }
    return int.tryParse(value);
  }

  double? toDoubleOrNull() {
    final value = this;
    if (value == null) {
      return null;
    }
    return double.tryParse(value);
  }

  String? truncate(int maxLength, {String suffix = '...'}) {
    final value = this;
    if (value == null || value.length <= maxLength) {
      return value;
    }
    return '${value.substring(0, maxLength)}$suffix';
  }
}
