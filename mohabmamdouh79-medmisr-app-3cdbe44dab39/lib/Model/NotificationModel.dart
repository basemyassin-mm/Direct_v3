import 'dart:async';

import 'package:flutter/material.dart';

class NotificationModel with ChangeNotifier {
  String _notificationCount = "0" ;
  bool _showBadge = false;

  getNotificationCount() => _notificationCount;
  getShowBadge ()=> _showBadge;


  void changeStateNotificationCount(String value){
    _notificationCount = value;
    notifyListeners();
  }

  void changeStateShowBadge(bool value){
    _showBadge = value;
    notifyListeners();
  }



}



