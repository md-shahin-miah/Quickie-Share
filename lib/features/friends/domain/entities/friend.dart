/// A device the user chose to remember. Transfers from a friend can skip the
/// consent prompt when [alwaysAccept] is on (the default), and a friend can find this phone
/// even when the Receive screen is closed.
class Friend {
  const Friend({
    required this.id,
    required this.name,
    required this.model,
    required this.colorIndex,
    this.alwaysAccept = true,
    this.lastHost,
    this.lastPort,
    required this.addedAt,
  });

  final String id;
  final String name;
  final String model;
  final int colorIndex;
  final bool alwaysAccept;
  final String? lastHost;
  final int? lastPort;
  final DateTime addedAt;

  Friend copyWith({
    String? name,
    String? model,
    int? colorIndex,
    bool? alwaysAccept,
    String? lastHost,
    int? lastPort,
  }) => Friend(
    id: id,
    name: name ?? this.name,
    model: model ?? this.model,
    colorIndex: colorIndex ?? this.colorIndex,
    alwaysAccept: alwaysAccept ?? this.alwaysAccept,
    lastHost: lastHost ?? this.lastHost,
    lastPort: lastPort ?? this.lastPort,
    addedAt: addedAt,
  );
}
