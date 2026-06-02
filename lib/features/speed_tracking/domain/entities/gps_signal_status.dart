enum GpsSignalStatus {
  disabled('Offline', 'Location services disabled'),
  searching('Searching', 'Waiting for satellite lock'),
  weak('Weak', 'Low confidence GPS'),
  moderate('Stable', 'Standard GPS precision'),
  strong('Strong', 'High precision GPS'),
  precise('Precise', 'Excellent GPS precision');

  const GpsSignalStatus(this.label, this.description);

  final String label;
  final String description;
}
