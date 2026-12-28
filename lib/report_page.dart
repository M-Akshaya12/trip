import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'trip_storage.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  List<dynamic> trips = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadReport();
  }

  Future<void> loadReport() async {
    try {
      final data = await TripStorage.loadTrips();

      if (!mounted) return;

      setState(() {
        trips = List<dynamic>.from(data);
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  String generateReport() {
    String report = 'TRIP ORGANIZER REPORT\n\n';
    report += 'Total Trips: ${trips.length}\n\n';

    for (var trip in trips) {
      report += 'Destination: ${trip['destination']}\n';
      report += 'Start Date: ${trip['startDate']}\n';
      report += 'End Date: ${trip['endDate']}\n';
      report += 'Budget: Rs. ${trip['budget']}\n\n';
    }

    return report;
  }

  Future<void> copyReport() async {
    await Clipboard.setData(
      ClipboardData(text: generateReport()),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Report copied successfully'),
      ),
    );
  }

  Future<void> shareEmail() async {
    final Uri gmailUri = Uri.https(
      'mail.google.com',
      '/mail/',
      {
        'view': 'cm',
        'fs': '1',
        'tf': '1',
        'su': 'My Trip Organizer Report',
        'body': generateReport(),
      },
    );

    try {
      final result = await launchUrl(
        gmailUri,
        mode: LaunchMode.platformDefault,
      );

      if (!result && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open Gmail'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open Gmail'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip Report'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Column(
              children: [
                const SizedBox(height: 20),
                const Icon(
                  Icons.assessment,
                  size: 70,
                  color: Colors.blue,
                ),
                Text(
                  'Total Trips: ${trips.length}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Expanded(
                  child: trips.isEmpty
                      ? const Center(
                          child: Text('No saved trips'),
                        )
                      : ListView.builder(
                          itemCount: trips.length,
                          itemBuilder: (context, index) {
                            final trip = trips[index];

                            return Card(
                              margin: const EdgeInsets.all(10),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.flight,
                                  color: Colors.blue,
                                ),
                                title: Text(
                                  '${trip['destination']}',
                                ),
                                subtitle: Text(
                                  'Budget: ₹${trip['budget']}',
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      ElevatedButton.icon(
                        onPressed: copyReport,
                        icon: const Icon(Icons.copy),
                        label: const Text('Copy Report'),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: shareEmail,
                        icon: const Icon(Icons.email),
                        label: const Text('Share via Email'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}