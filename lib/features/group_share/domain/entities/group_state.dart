class GroupMemberView {
  const GroupMemberView({
    required this.id,
    required this.name,
    required this.colorIndex,
  });
  final String id;
  final String name;
  final int colorIndex;
}

class GroupHostState {
  const GroupHostState({
    required this.code,
    required this.qrData,
    required this.members,
    this.joining = 0,
    this.sending = false,
    this.transferIds = const [],
    this.hotspotSsid,
    this.hotspotPassphrase,
  });

  final String code;
  final String qrData;
  final List<GroupMemberView> members;

  /// Phones in the middle of joining.
  final int joining;
  final bool sending;
  final List<String> transferIds;
  final String? hotspotSsid;
  final String? hotspotPassphrase;

  GroupHostState copyWith({
    String? qrData,
    List<GroupMemberView>? members,
    int? joining,
    bool? sending,
    List<String>? transferIds,
    String? hotspotSsid,
    String? hotspotPassphrase,
  }) => GroupHostState(
    code: code,
    qrData: qrData ?? this.qrData,
    members: members ?? this.members,
    joining: joining ?? this.joining,
    sending: sending ?? this.sending,
    transferIds: transferIds ?? this.transferIds,
    hotspotSsid: hotspotSsid ?? this.hotspotSsid,
    hotspotPassphrase: hotspotPassphrase ?? this.hotspotPassphrase,
  );
}
