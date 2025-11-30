class Trip {
  final String id;
  final String title;
  final DateTime date;
  final List<String> landmarkIds;

  const Trip({
    required this.id,
    required this.title,
    required this.date,
    this.landmarkIds = const [],
  });
}
