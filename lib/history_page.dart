import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  DatabaseReference get _historyRef => FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL:
            'https://assessment3-1cb6b-default-rtdb.asia-southeast1.firebasedatabase.app',
      ).ref('danger_history');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Danger History',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: _historyRef.onValue,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Failed to load danger history.'));
          }

          if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
            return const Center(child: Text('No danger detected yet.'));
          }

          final rawData = Map<dynamic, dynamic>.from(
            snapshot.data!.snapshot.value as Map,
          );

          final items = rawData.entries.map((entry) {
            final value = Map<dynamic, dynamic>.from(entry.value as Map);
            final timestamp = (value['timestamp'] as num?)?.toInt() ?? 0;
            return <String, dynamic>{
              'key': entry.key.toString(),
              'distance': value['distance'],
              'temp': value['temp'],
              'hum': value['hum'],
              'light': value['light'],
              'timestamp': timestamp,
            };
          }).toList()
            ..sort(
              (a, b) => (b['timestamp'] as int).compareTo(a['timestamp'] as int),
            );

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              final distance = (item['distance'] as num?)?.toDouble() ?? 0;
              final temp = (item['temp'] as num?)?.toDouble() ?? 0;
              final hum = (item['hum'] as num?)?.toDouble() ?? 0;
              final light = (item['light'] as num?)?.toDouble() ?? 0;
              final dt = DateTime.fromMillisecondsSinceEpoch(
                item['timestamp'] as int,
              ).toLocal();
              final dateText = dt.toString().split('.').first;

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xffffd7d7)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.red,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Danger detected',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            dateText,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _metricChip(
                            label: 'Distance',
                            value: '${distance.toStringAsFixed(1)} cm',
                          ),
                          _metricChip(
                            label: 'Temp',
                            value: '${temp.toStringAsFixed(1)} C',
                          ),
                          _metricChip(
                            label: 'Humidity',
                            value: '${hum.toStringAsFixed(1)} %',
                          ),
                          _metricChip(
                            label: 'Light',
                            value: light.toStringAsFixed(1),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _metricChip({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xfff7f8fb),
        borderRadius: BorderRadius.circular(10),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, fontSize: 12.5),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
