import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:projet1/pages/room_booking_screen.dart';
import 'package:projet1/pages/my_bookings_screen.dart';
import 'package:projet1/pages/ai_assistant_screen.dart';
import 'resource_management_screen.dart';
import 'statistics_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance.collection('users').doc(user!.uid).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final role = snapshot.data!.data()?['role'] ?? 'etudiant';

        if (role == 'responsable') {
          return _responsableHome(context);
        }

        return _studentHome(context);
      },
    );
  }

  // Espace responsable
  Widget _responsableHome(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FB),
      appBar: AppBar(backgroundColor: const Color(0xFF142D50),
        foregroundColor: Colors.white, centerTitle: true,
        title: const Text('Campus Manager', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: double.infinity,padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(gradient: const LinearGradient(
                  colors: [
                    Color(0xFF142D50),
                    Color(0xFF2457A7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.admin_panel_settings,
                    color: Colors.white,
                    size: 42,
                  ),
                  const SizedBox(height: 20),
                  const Text('Bienvenue, Responsable !', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  const Text('Gérez les ressources et suivez les activités du campus.', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 18),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15),borderRadius: BorderRadius.circular(20)),
                    child: const Text('ESPACE ADMINISTRATION', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            const Text('Tableau de bord', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: Color(0xFF142D50))),

            const SizedBox(height: 8),

            const Text('Que souhaitez-vous gérer aujourd’hui ?', style: TextStyle(color: Colors.grey, fontSize: 14)),

            const SizedBox(height: 22),

            _adminCard(
              icon: Icons.domain,
              title: 'Gestion des ressources',
              description: 'Ajouter, modifier et gérer les salles et terrains.',
              color: const Color(0xFF2457A7),
              onTap: () {
                Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const ResourceManagementScreen()));
              },
            ),

            const SizedBox(height: 16),

            _adminCard(icon: Icons.bar_chart_rounded,
              title: 'Statistiques d’occupation', description: 'Consulter les réservations et les heures d’occupation.',
              color: const Color(0xFF7052B8),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const StatisticsScreen()));
              },
            ),

            const SizedBox(height: 25),

            const Center(
              child: Text('Réservation Campus • Administration', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  // Carte du responsable
  Widget _adminCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
  })
  {
    return Card(elevation: 3, shadowColor: Colors.black12, color: Colors.white, shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(20), child: Row(
            children: [
              Container(width: 58, height: 58, decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
                child: Icon(icon, color: color, size: 30)),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF142D50))),
                    const SizedBox(height: 7),
                    Text(description, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 17, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  // Espace étudiant
  Widget _studentHome(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(title: const Text('Réservation Campus'), backgroundColor: const Color(0xFF2457A7), foregroundColor: Colors.white, centerTitle: true),
      body: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bienvenue !', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Que souhaitez-vous réserver ?', style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 25),
            Expanded(child: GridView.count(crossAxisCount: 2, crossAxisSpacing: 15, mainAxisSpacing: 15,
                children: [
                  _serviceCard(Icons.meeting_room, 'Réserver une salle', Colors.blue,
                    onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const RoomBookingScreen()));
                    }),
                  _serviceCard(Icons.sports_soccer, 'Réserver un terrain', Colors.green,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const RoomBookingScreen(typeRessource: 'Terrain')));
                    }),
                  _serviceCard(Icons.calendar_month, 'Mes réservations', Colors.orange,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const MyBookingsScreen()));
                    }),
                  _serviceCard(Icons.qr_code_scanner, 'Scanner QR Code', Colors.purple,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const MyBookingsScreen()));
                    }),
                  _serviceCard(Icons.smart_toy, 'Assistant IA', Colors.teal,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const AiAssistantScreen()));
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _serviceCard(IconData icon, String title, Color color, {
        VoidCallback? onTap,
      }) {
    return Card(elevation: 3, shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18), onTap: onTap,
        child: Column(mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 42, color: color),
            const SizedBox(height: 12),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
