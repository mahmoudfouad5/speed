class Formatters {
  const Formatters._();

  static String speed(double value) => value.toStringAsFixed(0);

  static String averageSpeed(double value) => value.toStringAsFixed(1);

  static String distance(double value) {
    if (value < 1) {
      return '${(value * 1000).toStringAsFixed(0)} m';
    }
    return '${value.toStringAsFixed(2)} km';
  }
}
