import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'history_page.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});
  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final DatabaseReference _myRTDB = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: "https://assessment3-1cb6b-default-rtdb.asia-southeast1.firebasedatabase.app")
      .ref();

  String temp = '0', hum = '0', dist = '0', light = '0';
  bool ledSwitch = false;
  bool relaySwitch = false;
  bool isDanger = false;
  bool _dangerNotified = false;
  final List<double> _tempHistory = <double>[];
  final List<double> _humHistory = <double>[];
  final List<double> _distHistory = <double>[];
  static const int _maxChartPoints = 20;
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> _initNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _notificationsPlugin.initialize(settings);
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> _showDangerNotification(double distanceCm) async {
    const androidDetails = AndroidNotificationDetails(
      'ultrasonic_alert_channel',
      'Ultrasonic Alerts',
      channelDescription: 'Shows alert when object is too close',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);
    await _notificationsPlugin.show(
      1001,
      '! DANGER !',
      'Detected object at ${distanceCm.toStringAsFixed(1)} cm.',
      details,
    );
  }

  Future<void> _saveDangerHistory(double distanceCm) async {
    await _myRTDB.child('danger_history').push().set({
      'distance': distanceCm,
      'temp': double.tryParse(temp) ?? 0,
      'hum': double.tryParse(hum) ?? 0,
      'light': double.tryParse(light) ?? 0,
      'timestamp': ServerValue.timestamp,
      'userEmail': FirebaseAuth.instance.currentUser?.email ?? 'unknown',
    });
  }

  void _readSensor() {
    _myRTDB.child('sensor_data').onValue.listen((event) {
      if (event.snapshot.value == null) return;
      final data = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
      final distValue = double.tryParse(data['dist']?.toString() ?? '0') ?? 0;
      final tempValue = double.tryParse(data['temp']?.toString() ?? '0') ?? 0;
      final humValue = double.tryParse(data['hum']?.toString() ?? '0') ?? 0;
      final bool dangerFromDb = data['danger'] == true;
      final shouldDanger = dangerFromDb || (distValue > 0 && distValue <= 5);
      setState(() {
        temp = data['temp']?.toString() ?? '0';
        hum = data['hum']?.toString() ?? '0';
        dist = data['dist']?.toString() ?? '0';
        light = data['light']?.toString() ?? '0';
        isDanger = shouldDanger;
        _appendHistory(_tempHistory, tempValue);
        _appendHistory(_humHistory, humValue);
        _appendHistory(_distHistory, distValue);
        if (data['Actuator'] != null) {
          Map act = data['Actuator'];
          ledSwitch = act['ledStatus'] ?? false;
          relaySwitch = act['relayStatus'] ?? false;
        }
      });

      if (shouldDanger && !_dangerNotified) {
        _showDangerNotification(distValue);
        _saveDangerHistory(distValue);
        _dangerNotified = true;
      } else if (!shouldDanger) {
        _dangerNotified = false;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _initNotifications();
    _readSensor();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Cafe IoT Dashboard', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color(0xffffffff),
        elevation: 0,
        leading: const Padding(
          padding: EdgeInsets.all(8.0),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryPage()),
              );
            },
          ),
          IconButton(
              icon: const Icon(Icons.logout, color: Colors.black),
              onPressed: () => FirebaseAuth.instance.signOut()
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Live Monitoring", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: [
                _sensorCard("Temp", "$temp°C", Icons.thermostat, const Color(0xffff0707)),
                _sensorCard("Hum", "$hum%", Icons.water_drop, const Color(0xff004aff)),
                _sensorCard("Dist", "${dist}cm", Icons.settings_input_antenna, const Color(0xff29df00)),
                _sensorCard("Light", light, Icons.wb_sunny, const Color(0xffffcd00)),
              ],
            ),
            const SizedBox(height: 30),
            const Text("System Controls", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _statusCard(),
            const SizedBox(height: 8),

            _controlCard("Main LED", ledSwitch, (val) => _myRTDB.child('sensor_data/Actuator/ledStatus').set(val)),
            _controlCard("Passive Buzzer", relaySwitch, (val) => _myRTDB.child('sensor_data/Actuator/relayStatus').set(val)),
            const SizedBox(height: 24),
            const Text("Live Charts", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _chartCard("Temperature (°C)", _tempHistory, Colors.red.shade400),
            const SizedBox(height: 10),
            _chartCard("Humidity (%)", _humHistory, Colors.blue.shade500),
            const SizedBox(height: 10),
            _chartCard("Distance (cm)", _distHistory, Colors.green.shade500),
          ],
        ),
      ),
    );
  }

  Widget _sensorCard(String t, String v, IconData i, Color c) {
    return Container(
      decoration: BoxDecoration(
          color: c,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: c.withValues(alpha: 0.3), blurRadius: 5, offset: const Offset(0, 3))]
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(i, color: Colors.white, size: 35),
          const SizedBox(height: 5),
          Text(v, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          Text(t, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _controlCard(String t, bool s, Function(bool) f) {
    return Card(
      elevation: 2,
      color: const Color(0xffacacac),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(s ? Icons.play_circle_fill : Icons.stop_circle, color: s ? Colors.green : Colors.white),
        title: Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        trailing: Switch(
          value: s,
          onChanged: f,
          activeColor: const Color(0xff0052ff),
          inactiveTrackColor: Colors.grey[400],
        ),
      ),
    );
  }

  Widget _statusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDanger ? Colors.red.shade600 : Colors.white.withValues(alpha: 0.45),
        border: Border.all(
          color: isDanger
              ? Colors.red.shade700
              : const Color(0xffb9c1cf).withValues(alpha: 0.8),
          width: 1.2,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDanger
                ? Colors.red.withValues(alpha: 0.25)
                : Colors.white.withValues(alpha: 0.55),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 10),
          Expanded(
            child: Center(
              child: Text(
                isDanger
                    ? "! DANGER !"
                    : "Danger",
                style: TextStyle(
                  color: isDanger ? Colors.white : const Color(0xff4d5c70),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _appendHistory(List<double> list, double value) {
    list.add(value);
    if (list.length > _maxChartPoints) {
      list.removeAt(0);
    }
  }

  Widget _chartCard(String title, List<double> data, Color lineColor) {
    final latest = data.isEmpty ? '--' : data.last.toStringAsFixed(1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xffe6e8ee)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              Text(
                latest,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: lineColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 110,
            child: LineChart(_chartData(data, lineColor)),
          ),
        ],
      ),
    );
  }

  LineChartData _chartData(List<double> values, Color lineColor) {
    final points = values.isEmpty
        ? [const FlSpot(0, 0)]
        : List.generate(values.length, (i) => FlSpot(i.toDouble(), values[i]));

    final minY = values.isEmpty
        ? 0.0
        : (values.reduce((a, b) => a < b ? a : b) - 2).clamp(-1000, 1000).toDouble();
    final maxY = values.isEmpty
        ? 10.0
        : (values.reduce((a, b) => a > b ? a : b) + 2).clamp(-1000, 1000).toDouble();

    return LineChartData(
      minX: 0,
      maxX: (points.length - 1).toDouble().clamp(0, _maxChartPoints.toDouble()),
      minY: minY,
      maxY: maxY == minY ? maxY + 1 : maxY,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: (maxY - minY) / 3 == 0 ? 1 : (maxY - minY) / 3,
        getDrawingHorizontalLine: (value) => FlLine(
          color: const Color(0xffe8ebf2),
          strokeWidth: 1,
          dashArray: [5, 4],
        ),
      ),
      titlesData: const FlTitlesData(
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: points,
          isCurved: true,
          color: lineColor,
          barWidth: 2.4,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: lineColor.withValues(alpha: 0.08),
          ),
        ),
      ],
    );
  }
}