import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:gal/gal.dart';
import 'ticket_repository.dart';
import 'app_colors.dart';
import 'widgets/labeled_field.dart';
import 'widgets/dotted_box.dart';

class GenerateSection extends StatefulWidget {
  const GenerateSection({super.key});

  @override
  State<GenerateSection> createState() => _GenerateSectionState();
}

class _GenerateSectionState extends State<GenerateSection> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController namaController = TextEditingController();
  final TextEditingController namaAcaraController = TextEditingController();
  final TextEditingController kodeAcaraController = TextEditingController();
  final TextEditingController lokasiController = TextEditingController();
  final TextEditingController kuotaController = TextEditingController();

  final GlobalKey _qrBoundaryKey = GlobalKey();
  bool _sedangMengunduh = false;

  DateTime? tanggalAcara;
  TicketData? tiketTerbuat;

  String formatTanggal(DateTime tanggal) {
    const namaBulan = [
      "Jan", "Feb", "Mar", "Apr", "Mei", "Jun",
      "Jul", "Agu", "Sep", "Okt", "Nov", "Des",
    ];
    return "${tanggal.day} ${namaBulan[tanggal.month - 1]} ${tanggal.year}";
  }

  Future<void> pilihTanggal() async {
    final DateTime? hasil = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    ); 
    if (hasil != null) {
      setState(() {
        tanggalAcara = hasil;
      });
    }
  }

  void generateTiket() {
    if (tanggalAcara == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tanggal acara wajib dipilih")),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final int kuota = int.tryParse(kuotaController.text) ?? 0;
    final int sudahDibuat = TicketRepository.jumlahTiketDibuat(
      kodeAcaraController.text.trim(),
    );

    if (sudahDibuat >= kuota) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Kuota tiket untuk acara ini sudah penuh")),
      );
      return;
    }

    final String idTiket = DateTime.now().millisecondsSinceEpoch.toString();

    final TicketData tiketBaru = TicketData(
      idTiket: idTiket,
      namaPeserta: namaController.text.trim(),
      namaAcara: namaAcaraController.text.trim(),
      kodeAcara: kodeAcaraController.text.trim(),
      tanggalAcara: formatTanggal(tanggalAcara!),
      lokasiAcara: lokasiController.text.trim(),
      kuotaAcara: kuota,
      waktuGenerate: DateTime.now(),
    ); 

    TicketRepository.tambahTiket(tiketBaru);

    setState(() {
      tiketTerbuat = tiketBaru;
    });
  }

  String get qrData {
    return jsonEncode({
      "idTiket": tiketTerbuat!.idTiket,
      "nama": tiketTerbuat!.namaPeserta,
      "kodeAcara": tiketTerbuat!.kodeAcara,
    });
  }

  // Mengubah widget QR menjadi gambar PNG
  Future<void> unduhQr() async {
    if (_sedangMengunduh) return;

    setState(() => _sedangMengunduh = true);
    try {
      final boundary = _qrBoundaryKey.currentContext!.findRenderObject()
          as RenderRepaintBoundary;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      await Gal.putImageBytes(
        pngBytes,
        name: "tiket_${tiketTerbuat!.kodeAcara}_${tiketTerbuat!.idTiket}",
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("QR tiket berhasil disimpan ke galeri")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal menyimpan QR: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _sedangMengunduh = false);
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    namaAcaraController.dispose();
    kodeAcaraController.dispose();
    lokasiController.dispose();
    kuotaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Kartu form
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
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  "Detail Peserta",
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Isi data peserta dan detail acara. QR tiket akan otomatis dibuat.",
                  style: TextStyle(fontSize: 13, color: Colors.black54),
                ), 
                const SizedBox(height: 18),
                LabeledField(
                  label: "Nama Peserta",
                  hint: "eg.Farah Amaliya I.",
                  controller: namaController,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Wajib diisi" : null,
                ), 
                const SizedBox(height: 14),
                LabeledField(
                  label: "Nama Acara",
                  hint: "eg. Seminar Nasional TI",
                  controller: namaAcaraController,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Wajib diisi" : null,
                ),
                const SizedBox(height: 14),
                LabeledField(
                  label: "Kode Acara",
                  hint: "eg. TEDX-UI-2026",
                  controller: kodeAcaraController,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Wajib diisi" : null,
                ), 
                const SizedBox(height: 14),
                LabeledField(
                  label: "Tanggal Acara",
                  hint: "Pilih tanggal",
                  controller: TextEditingController(
                    text: tanggalAcara == null ? "" : formatTanggal(tanggalAcara!),
                  ),
                  readOnly: true,
                  onTap: pilihTanggal,
                  suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                ),
                const SizedBox(height: 14),
                LabeledField(
                  label: "Lokasi Acara",
                  hint: "eg. Amphitarium Kampus 4 Universitas Ahmad Dahlan",
                  controller: lokasiController,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "Wajib diisi" : null,
                ), 
                const SizedBox(height: 14),
                LabeledField(
                  label: "Kuota Peserta",
                  hint: "eg. 100",
                  controller: kuotaController,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return "Wajib diisi";
                    if (int.tryParse(v) == null || int.parse(v) <= 0) {
                      return "Harus angka lebih dari 0";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                GradientButton(
                  label: "Buat Tiket QR",
                  onPressed: generateTiket,
                ), 
              ],
            ), 
          ), 
        ), 

        const SizedBox(height: 16),

        // Kartu hasil QR / placeholder kosong
        if (tiketTerbuat == null)
          _EmptyPlaceholder(
            pesan: "Tiket akan muncul di sini setelah kamu mengisi form.",
          ) 
        else
          Container(
            width: double.infinity,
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
              children: [
                // RepaintBoundary membungkus area yang akan di-capture
                RepaintBoundary(
                  key: _qrBoundaryKey,
                  child: Container(
                    width: double.infinity,
                    alignment: Alignment.center,
                    color: Colors.white,
                    padding: const EdgeInsets.all(12),
                    child: QrImageView(
                      data: qrData,
                      version: QrVersions.auto,
                      size: 190,
                    ),
                  ),
                ),
                const Divider(height: 28),
                _BarisInfo(label: "Peserta", value: tiketTerbuat!.namaPeserta),
                _BarisInfo(label: "Acara", value: tiketTerbuat!.namaAcara),
                _BarisInfo(label: "Kode", value: tiketTerbuat!.kodeAcara),
                _BarisInfo(label: "Tanggal", value: tiketTerbuat!.tanggalAcara),
                _BarisInfo(label: "Lokasi", value: tiketTerbuat!.lokasiAcara),
                _BarisInfo(
                  label: "Kuota",
                  value:
                      "${TicketRepository.jumlahTiketDibuat(tiketTerbuat!.kodeAcara)} / ${tiketTerbuat!.kuotaAcara}",
                ), 
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _sedangMengunduh ? null : unduhQr,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.purpleDark,
                      side: const BorderSide(color: AppColors.purpleDark),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ), 
                    icon: _sedangMengunduh
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ) 
                        : const Icon(Icons.download_rounded),
                    label: Text(
                      _sedangMengunduh ? "Menyimpan..." : "Unduh QR Code",
                    ), 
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

class _BarisInfo extends StatelessWidget {
  final String label;
  final String value;

  const _BarisInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPlaceholder extends StatelessWidget {
  final String pesan;

  const _EmptyPlaceholder({required this.pesan});

  @override
  Widget build(BuildContext context) {
    return DottedBox(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.purpleSoft,
              shape: BoxShape.circle,
            ), 
            child: const Icon(Icons.grid_view_rounded, color: AppColors.purple),
          ),
          const SizedBox(height: 14),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54, fontSize: 13),
          ),
        ],
      ), 
    ); 
  }
}