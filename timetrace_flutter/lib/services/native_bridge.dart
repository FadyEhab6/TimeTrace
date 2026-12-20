
import 'package:flutter/services.dart';

class NativeBridge {
  static const MethodChannel _channel =
      MethodChannel('com.timetrace/data');

  Future<List<Map<String, dynamic>>> getActivities() async {
    final result =
        await _channel.invokeListMethod<dynamic>('getActivities');

    if (result == null) {
      throw Exception('Failed to load activities from Android.');
    }

    return result.map((item) {
      return Map<String, dynamic>.from(item as Map);
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    final result =
        await _channel.invokeListMethod<dynamic>('getCategories');

    if (result == null) {
      throw Exception('Failed to load categories from Android.');
    }

    return result.map((item) {
      return Map<String, dynamic>.from(item as Map);
    }).toList();
  }
}
