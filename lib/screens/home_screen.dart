import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/time_service.dart';
import 'time_display_screen.dart';

class TimeScreen extends StatefulWidget {
  @override
  _TimeScreenState createState() => _TimeScreenState();
}

class _TimeScreenState extends State<TimeScreen> {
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
      appBar: AppBar(title: Text("Home Screen")),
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
              "Timezone: ${dhakaTime.location.name}",
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 10),
            Text(
              "Offset: ${offset.inMilliseconds} ms",
              style: TextStyle(color: Colors.orange),
            ),
            SizedBox(height: 20),
            _buildStatusText(),
            SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => TimeDisplayScreen()),
                );
              },
              child: Text("Verify on Second Screen"),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildStatusText() {
    if (TrueTime().isSecure) {
      return Text(
        "✅ Synced (Synchronous)",
        style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
      );
    } else {
      return Text(
        "❌ Offline (Device Time)",
        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
      );
    }
  }
}
