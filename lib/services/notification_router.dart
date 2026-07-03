import 'package:flutter/foundation.dart';

/// Routes notification taps to the correct app tab.
class NotificationRouter extends ChangeNotifier {
  int? pendingTabIndex;

  void navigateToTab(int index) {
    pendingTabIndex = index;
    notifyListeners();
  }

  void clearPendingNavigation() {
    if (pendingTabIndex != null) {
      pendingTabIndex = null;
      notifyListeners();
    }
  }
}

enum NotificationTab { map, places, family, history, alerts }

extension NotificationTabIndex on NotificationTab {
  int get tabIndex {
    switch (this) {
      case NotificationTab.map:
        return 0;
      case NotificationTab.places:
        return 1;
      case NotificationTab.family:
        return 2;
      case NotificationTab.history:
        return 3;
      case NotificationTab.alerts:
        return 4;
    }
  }
}
