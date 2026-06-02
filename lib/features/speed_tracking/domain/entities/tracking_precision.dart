enum TrackingPrecision {
  balanced('Balanced', 'Battery-aware tracking'),
  ultra('Ultra', 'Maximum GPS precision');

  const TrackingPrecision(this.label, this.description);

  final String label;
  final String description;
}
