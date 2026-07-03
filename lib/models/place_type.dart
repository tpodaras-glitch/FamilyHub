enum PlaceType {
  home,
  school,
  activities,
  friends,
  emergency,
  other;

  String get label {
    switch (this) {
      case PlaceType.home:
        return 'Home';
      case PlaceType.school:
        return 'School';
      case PlaceType.activities:
        return 'Activities';
      case PlaceType.friends:
        return 'Friends';
      case PlaceType.emergency:
        return 'Emergency';
      case PlaceType.other:
        return 'Other';
    }
  }

  String get iconName {
    switch (this) {
      case PlaceType.home:
        return 'home';
      case PlaceType.school:
        return 'school';
      case PlaceType.activities:
        return 'sports_soccer';
      case PlaceType.friends:
        return 'people';
      case PlaceType.emergency:
        return 'local_hospital';
      case PlaceType.other:
        return 'place';
    }
  }

  static PlaceType fromString(String value) {
    return PlaceType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => PlaceType.other,
    );
  }
}
