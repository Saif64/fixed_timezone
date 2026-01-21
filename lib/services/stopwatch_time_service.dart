import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class StopwatchTimeService {
  static final StopwatchTimeService _instance = StopwatchTimeService._internal();
  factory StopwatchTimeService() => _instance;
  StopwatchTimeService._internal();

  DateTime? _syncTime;
  final Stopwatch _stopwatch = Stopwatch();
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
          _syncTime = HttpDate.parse(dateHeader);
          _stopwatch.reset();
          _stopwatch.start();
          _isSynced = true;
          print("StopwatchTimeService synced with HTTP. RefTime: $_syncTime");
        }
      }
    } catch (e) {
      print("Failed to sync stopwatch time service: $e");
    }
  }


  DateTime get nowUtc {
    if (!_isSynced || _syncTime == null) {
      return DateTime.now().toUtc();
    }
    return _syncTime!.add(_stopwatch.elapsed);
  }

  tz.TZDateTime get nowDhaka {
    final dhakaLocation = tz.getLocation('Asia/Dhaka');
    return tz.TZDateTime.from(nowUtc, dhakaLocation);
  }

  bool get isSecure => _isSynced;
  Duration get elapsedSinceSync => _stopwatch.elapsed;
}
