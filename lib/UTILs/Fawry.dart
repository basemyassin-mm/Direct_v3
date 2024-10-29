import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Fawry {
  factory Fawry() => _instance;

  Fawry.private(MethodChannel platformChannel) : _channel = platformChannel;

  final MethodChannel _channel;

  static final Fawry _instance = Fawry.private(const MethodChannel('payFawry'));

  Future<void> pay({
    required double amount,
    required String language,
    Map<String, dynamic>? parameters,
  }) async {
    await _channel.invokeMethod('payFawryw', <dynamic, dynamic>{
      'amount': amount,
      'language': language,
      'parameters': parameters,
    });
  }
}