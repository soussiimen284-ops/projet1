import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

// Écran des statistiques d'occupation des ressources.
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  DateTime selectedDate = DateTime.now();

  // Choisir la date des statistiques.
  Future<void> choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // Calculer la durée d'une réservation.
  double calculerHeures(dynamic duration) {
    if (duration is num) return duration.toDouble();
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final debutJour = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );

    final finJour = debutJour.add(const Duration(days: 1));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Statistiques d’occupation'),
        backgroundColor: const Color(0xFF2457A7),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .where(
          'startAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(debutJour),
        )
            .where(
          'startAt',
          isLessThan: Timestamp.fromDate(finJour),
        )
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Erreur : ${snapshot.error}',
                  textAlign: TextAlign.center),
              ),
            );
          }

          final bookings = snapshot.data?.docs ?? [];

          final reservationsValides = bookings.where((doc) {
            final status = doc.data()['status'];
            return status == 'confirmed' || status == 'present';
          }).toList();

          final Map<String, double> heuresParRessource = {};
          final Map<String, String> nomsRessources = {};

          for (final doc in reservationsValides) {
            final data = doc.data();
            final roomId = data['roomId']?.toString() ?? '';
            final roomName = data['roomName']?.toString() ?? 'Ressource';

            if (roomId.isEmpty) continue;

            heuresParRessource[roomId] =
                (heuresParRessource[roomId] ?? 0) +
                    calculerHeures(data['duration']);

            nomsRessources[roomId] = roomName;
          }

          final totalReservations = reservationsValides.length;
          final totalHeures = heuresParRessource.values.fold<double>(
            0,
                (total, heures) => total + heures,
          );

          final entries = heuresParRessource.entries.toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.calendar_month,
                    color: Color(0xFF2457A7),
                  ),
                  title: const Text('Date des statistiques'),
                  subtitle: Text(
                    DateFormat('dd/MM/yyyy').format(selectedDate),
                  ),
                  trailing: IconButton(
                    onPressed: choisirDate,
                    icon: const Icon(Icons.edit_calendar),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      'Réservations',
                      '$totalReservations',
                      Icons.event_available,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      'Heures réservées',
                      '${totalHeures.toStringAsFixed(1)} h',
                      Icons.access_time,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              const Text(
                'Occupation par ressource',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              if (entries.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'Aucune réservation pour cette date.',
                      ),
                    ),
                  ),
                )
              else ...[
                SizedBox(
                  height: 260,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: entries
                          .map((entry) => entry.value)
                          .reduce((a, b) => a > b ? a : b) +
                          1,
                      barGroups: List.generate(entries.length, (index) {
                        return BarChartGroupData(
                          x: index,
                          barRods: [
                            BarChartRodData(
                              toY: entries[index].value,
                              width: 22,
                              color: const Color(0xFF2457A7),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ],
                        );
                      }),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: true),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();

                              if (index < 0 || index >= entries.length) {
                                return const SizedBox.shrink();
                              }

                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  nomsRessources[entries[index].key]!
                                      .length > 8
                                      ? '${nomsRessources[entries[index].key]!.substring(0, 8)}...'
                                      : nomsRessources[entries[index].key]!,
                                  style: const TextStyle(fontSize: 10),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: true),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                const Text(
                  'Détails par ressource',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),

                ...entries.map((entry) {
                  return Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.meeting_room,
                        color: Color(0xFF2457A7),
                      ),
                      title: Text(nomsRessources[entry.key]!),
                      trailing: Text(
                        '${entry.value.toStringAsFixed(1)} h',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2457A7),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ],
          );
        },
      ),
    );
  }

  // Afficher une carte statistique.
  Widget _statCard(String titre, String valeur, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 30, color: const Color(0xFF2457A7)),
            const SizedBox(height: 8),
            Text(
              valeur,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              titre,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}