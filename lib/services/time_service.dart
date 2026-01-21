import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class TrueTime {
  static final TrueTime _instance = TrueTime._internal();
  factory TrueTime() => _instance;
  TrueTime._internal();

  Duration _offset = Duration.zero;
  bool _isSynced = false;

  Future<void> init() async {
    tz.initializeTimeZones();
    await _sync();
  }

  Future<void> _sync() async {
    try {
      final response = await http.head(Uri.parse('https://www.google.com'));

      if (response.statusCode == 200) {
        final dateHeader = response.headers['date'];
        if (dateHeader != null) {
          final serverTime = HttpDate.parse(dateHeader);
          final deviceTime = DateTime.now();

          _offset = serverTime.difference(deviceTime);

          _isSynced = true;

          print("TrueTime synced with HTTP. Offset: $_offset");
        }
      }
    } catch (e) {
      print("Failed to sync time via HTTP: $e");
    }
  }

  DateTime get nowUtc {
    return DateTime.now().add(_offset).toUtc();
  }

  tz.TZDateTime get nowDhaka {
    final dhakaLocation = tz.getLocation('Asia/Dhaka');
    return tz.TZDateTime.from(nowUtc, dhakaLocation);
  }

  bool get isSecure => _isSynced;
  Duration get offset => _offset;
}
