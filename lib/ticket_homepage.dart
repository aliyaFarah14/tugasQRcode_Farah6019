import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'widgets/segmented_toggle.dart';
import 'generate_qr.dart';
import 'scan.dart';
import 'history.dart';

class TicketHomePage extends StatefulWidget {
  const TicketHomePage({super.key});

  @override
  State<TicketHomePage> createState() => _TicketHomePageState();
}

class _TicketHomePageState extends State<TicketHomePage> {
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              // Header brand + tombol riwayat
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      "assets/images/chipass.png",
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "CampouzPass",
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          "Tiket Acara Kampus",
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    style: IconButton.styleFrom(backgroundColor: Colors.white),
                    icon: const Icon(Icons.history_rounded, color: AppColors.purpleDark),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const HistoryPage()),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Judul besar + deskripsi
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                    color: Colors.black87,
                  ),
                  children: [
                    TextSpan(text: "Terbitkan tiket, "),
                    TextSpan(
                      text: "scan di pintu",
                      style: TextStyle(color: AppColors.purpleDark),
                    ),
                    TextSpan(text: ", selesai dalam sekejap."),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Buat QR tiket berisi nama peserta & detail acara. Panitia scan lewat kamera untuk validasi masuk — sistem otomatis menolak tiket yang sudah dipakai.",
                style: TextStyle(fontSize: 13, color: Colors.black54, height: 1.4),
              ),

              const SizedBox(height: 20),

              SegmentedToggle(
                selectedIndex: selectedTab,
                options: const ["Generate Tiket", "Scan Pintu Masuk"],
                onChanged: (index) => setState(() => selectedTab = index),
              ),

              const SizedBox(height: 20),

              if (selectedTab == 0) const GenerateSection() else const ScanSection(),
            ],
          ),
        ),
      ),
    );
  }
}