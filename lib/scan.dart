import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'ticket_repository.dart';import 'app_colors.dart';
import 'widgets/dotted_box.dart';

class ScanSection extends StatefulWidget {
  const ScanSection({super.key});

  @override
  State<ScanSection> createState() => _ScanSectionState();
}

class _ScanSectionState extends State<ScanSection> {
  bool isScanning = false;
  bool isProcessing = false;

  TicketData? tiketDikenali;
  String? statusTiket;
  Color statusColor = AppColors.purple;

  void mulaiScan() {
    setState(() {
      isScanning = true;
      statusTiket = null;
      tiketDikenali = null;
    });
  }

  void hentikanScan() {
    setState(() {
      isScanning = false;
    });
  }

  void onDetect(BarcodeCapture capture) {
    if (isProcessing) return;

    final String? rawValue = capture.barcodes.first.rawValue;
    if (rawValue == null) return;

    isProcessing = true;

    try {
      final Map<String, dynamic> dataQr = jsonDecode(rawValue);
      final String idTiket = dataQr["idTiket"] ?? "";
      final TicketData? tiket = TicketRepository.cariTiket(idTiket);

      if (tiket == null) {
        setState(() {
          tiketDikenali = null;
          statusTiket = "Tiket tidak terdaftar";
          statusColor = AppColors.warning;
        });

        TicketRepository.tambahRiwayatScan(
          ScanHistoryEntry(
            idTiket: idTiket,
            namaPeserta: dataQr["nama"] ?? "-",
            kodeAcara: dataQr["kodeAcara"] ?? "-",
            waktuScan: DateTime.now(),
            status: "tidak_terdaftar",
          ), 
        );
      } else if (tiket.sudahDigunakan) {
        setState(() {
          tiketDikenali = tiket;
          statusTiket = "Tiket sudah pernah digunakan";
          statusColor = AppColors.danger;
        });

        TicketRepository.tambahRiwayatScan(
          ScanHistoryEntry(
            idTiket: tiket.idTiket,
            namaPeserta: tiket.namaPeserta,
            kodeAcara: tiket.kodeAcara,
            waktuScan: DateTime.now(),
            status: "sudah_dipakai",
          ),
        );
      } else {
        tiket.sudahDigunakan = true;
        tiket.waktuScan = DateTime.now();

        setState(() {
          tiketDikenali = tiket;
          statusTiket = "Tiket valid, selamat datang!";
          statusColor = AppColors.success;
        });

        TicketRepository.tambahRiwayatScan(
          ScanHistoryEntry(
            idTiket: tiket.idTiket,
            namaPeserta: tiket.namaPeserta,
            kodeAcara: tiket.kodeAcara,
            waktuScan: DateTime.now(),
            status: "valid",
          ),
        );
      }
    } catch (e) {
      setState(() {
        tiketDikenali = null;
        statusTiket = "QR Code tidak dikenali";
        statusColor = AppColors.warning;
      });
    }

    Future.delayed(const Duration(seconds: 2), () {
      isProcessing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Kartu kamera scanner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ), 
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Kamera Scanner",
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isScanning ? AppColors.success : Colors.black26,
                          shape: BoxShape.circle,
                        ),
                      ), 
                      const SizedBox(width: 6),
                      Text(
                        isScanning ? "Aktif" : "Nonaktif",
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                      ), 
                    ],
                  ), 
                ],
              ), 
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 3 / 4,
                  child: isScanning
                      ? MobileScanner(onDetect: onDetect)
                      : Container(
                          color: Colors.black,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.all(24),
                          child: const Text(
                            "Kamera belum aktif. Klik Mulai Scan untuk memulai.",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              GradientButton(
                label: isScanning ? "Hentikan Scan" : "Mulai Scan",
                icon: isScanning ? Icons.stop_circle_outlined : Icons.qr_code_scanner,
                onPressed: isScanning ? hentikanScan : mulaiScan,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Kartu hasil validasi
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Hasil Validasi",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ), 
              const SizedBox(height: 4),
              const Text(
                "Arahkan QR ke kamera untuk memvalidasi tiket.",
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 16),
              if (statusTiket == null)
                DottedBox(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.purpleSoft,
                          shape: BoxShape.circle,
                        ), 
                        child: const Icon(
                          Icons.grid_view_rounded,
                          color: AppColors.purple,
                        ), 
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        "Menunggu QR tiket...",
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        statusColor == AppColors.success
                            ? Icons.check_circle
                            : statusColor == AppColors.danger
                                ? Icons.cancel
                                : Icons.error_outline,
                        color: statusColor,
                        size: 40,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        statusTiket!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                      if (tiketDikenali != null) ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Peserta: ${tiketDikenali!.namaPeserta}"),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Acara: ${tiketDikenali!.namaAcara}"),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Kode: ${tiketDikenali!.kodeAcara}"),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Tanggal: ${tiketDikenali!.tanggalAcara}"),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Lokasi: ${tiketDikenali!.lokasiAcara}"),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 20),
        const FooterNote(),
      ],
    );
  }
}