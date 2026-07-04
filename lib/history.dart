import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:convert';
import 'ticket_repository.dart';import 'app_colors.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void tampilkanQrDialog(TicketData tiket) {
    final String qrData = jsonEncode({
      "idTiket": tiket.idTiket,
      "nama": tiket.namaPeserta,
      "kodeAcara": tiket.kodeAcara,
    });

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tiket.namaPeserta),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QrImageView(data: qrData, version: QrVersions.auto, size: 200),
            const SizedBox(height: 12),
            Text("${tiket.namaAcara} • ${tiket.kodeAcara}"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tutup"),
          ), 
        ],
      ), 
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Riwayat Tiket"),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: "Tiket Dibuat"),
            Tab(text: "Riwayat Scan"),
          ],
        ), 
      ), 
      body: GradientBackground(
        child: TabBarView(
          controller: _tabController,
          children: [
            _daftarTiketDibuat(),
            _daftarRiwayatScan(),
          ],
        ), 
      ), 
    ); 
  }

  Widget _daftarTiketDibuat() {
    final tiketList = TicketRepository.generatedTickets.reversed.toList();

    if (tiketList.isEmpty) {
      return const _KosongInfo(pesan: "Belum ada tiket yang dibuat");
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: tiketList.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final tiket = tiketList[index];
        return Card(
          elevation: 1,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: tiket.sudahDigunakan
                  ? Colors.red.withValues(alpha: 0.15)
                  : Colors.green.withValues(alpha: 0.15),
              child: Icon(
                Icons.confirmation_number_outlined,
                color: tiket.sudahDigunakan ? Colors.red : Colors.green,
              ),
            ), 
            title: Text(tiket.namaPeserta),
            subtitle: Text(
              "${tiket.namaAcara} • ${tiket.tanggalAcara}\n${tiket.lokasiAcara}",
            ), 
            isThreeLine: true,
            trailing: Chip(
              label: Text(
                tiket.sudahDigunakan ? "Sudah masuk" : "Belum masuk",
                style: const TextStyle(fontSize: 11, color: Colors.white),
              ),
              backgroundColor: tiket.sudahDigunakan ? Colors.red : Colors.green,
              padding: EdgeInsets.zero,
            ), 
            onTap: () => tampilkanQrDialog(tiket),
          ), 
        );
      },
    ); 
  }

  Widget _daftarRiwayatScan() {
    final riwayatList = TicketRepository.scanHistory.reversed.toList();

    if (riwayatList.isEmpty) {
      return const _KosongInfo(pesan: "Belum ada riwayat scan");
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: riwayatList.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final riwayat = riwayatList[index];

        late Color warna;
        late String label;
        switch (riwayat.status) {
          case "valid":
            warna = Colors.green;
            label = "Valid";
            break;
          case "sudah dipakai":
            warna = Colors.red;
            label = "Sudah dipakai";
            break;
          default:
            warna = Colors.orange;
            label = "Tidak terdaftar";
        }

        final waktu = riwayat.waktuScan;
        final jamMenit =
            "${waktu.hour.toString().padLeft(2, '0')}:${waktu.minute.toString().padLeft(2, '0')}";

        return Card(
          elevation: 1,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: warna.withValues(alpha: 0.15),
              child: Icon(Icons.qr_code_scanner, color: warna),
            ),
            title: Text(riwayat.namaPeserta),
            subtitle: Text("${riwayat.kodeAcara} • Pukul $jamMenit"),
            trailing: Chip(
              label: Text(
                label,
                style: const TextStyle(fontSize: 11, color: Colors.white),
              ), 
              backgroundColor: warna,
              padding: EdgeInsets.zero,
            ), 
          ), 
        ); 
      },
    );
  }
}

class _KosongInfo extends StatelessWidget {
  final String pesan;

  const _KosongInfo({required this.pesan});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inbox_outlined, size: 56, color: Colors.black26),
          const SizedBox(height: 12),
          Text(pesan, style: const TextStyle(color: Colors.black45)),
        ],
      ), 
    ); 
  }
}