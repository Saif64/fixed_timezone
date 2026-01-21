import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/time_service.dart';

class TimeDisplayScreen extends StatefulWidget {
  @override
  _TimeDisplayScreenState createState() => _TimeDisplayScreenState();
}

class _TimeDisplayScreenState extends State<TimeDisplayScreen> {
  @override
  void initState() {
    super.initState();
    Stream.periodic(const Duration(seconds: 1)).listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final dhakaTime = TrueTime().nowDhaka;
    final deviceTime = DateTime.now();
    final offset = TrueTime().offset;

    final formattedDhaka = DateFormat('yyyy-MM-dd HH:mm:ss').format(dhakaTime);
    final formattedDevice =
        DateFormat('yyyy-MM-dd HH:mm:ss').format(deviceTime);

    return Scaffold(
      appBar: AppBar(title: Text("Verification Screen")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Device Time:",
                style: TextStyle(fontSize: 18, color: Colors.grey)),
            Text(formattedDevice, style: TextStyle(fontSize: 24)),
            SizedBox(height: 20),
            Text("Secure Dhaka Time:",
                style: TextStyle(fontSize: 18, color: Colors.tealAccent)),
            Text(
              formattedDhaka,
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              "NTP Offset: ${offset.inMilliseconds} ms",
              style: TextStyle(color: Colors.orange),
            ),
            SizedBox(height: 20),
            Text(
              "This screen uses synchronous TrueTime.",
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}
