enum MemberRole {
  parent,
  child,
  guest;

  String get label {
    switch (this) {
      case MemberRole.parent:
        return 'Parent';
      case MemberRole.child:
        return 'Child';
      case MemberRole.guest:
        return 'Guest';
    }
  }

  static MemberRole fromString(String value) {
    return MemberRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => MemberRole.guest,
    );
  }
}
