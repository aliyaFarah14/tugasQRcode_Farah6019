class TicketData {
  final String idTiket;
  final String namaPeserta;
  final String namaAcara;
  final String kodeAcara;
  final String tanggalAcara;
  final String lokasiAcara;
  final int kuotaAcara;
  final DateTime waktuGenerate;
  bool sudahDigunakan;
  DateTime? waktuScan;

  TicketData({
    required this.idTiket,
    required this.namaPeserta,
    required this.namaAcara,
    required this.kodeAcara,
    required this.tanggalAcara,
    required this.lokasiAcara,
    required this.kuotaAcara,
    required this.waktuGenerate,
    this.sudahDigunakan = false,
    this.waktuScan,
  });
}

class ScanHistoryEntry {
  final String idTiket;
  final String namaPeserta;
  final String kodeAcara;
  final DateTime waktuScan;
  final String status;

  ScanHistoryEntry({
    required this.idTiket,
    required this.namaPeserta,
    required this.kodeAcara,
    required this.waktuScan,
    required this.status,
  });
}

class TicketRepository {
  TicketRepository._();

  static final List<TicketData> generatedTickets = [];
  static final List<ScanHistoryEntry> scanHistory = [];

  // Menghitung berapa tiket yang sudah dibuat untuk satu kode acara
  static int jumlahTiketDibuat(String kodeAcara) {
    return generatedTickets.where((t) => t.kodeAcara == kodeAcara).length;
  }

  static void tambahTiket(TicketData ticket) {
    generatedTickets.add(ticket);
  }

  static void tambahRiwayatScan(ScanHistoryEntry entry) {
    scanHistory.add(entry);
  }

  // Mencari tiket berdasarkan idTiket
  static TicketData? cariTiket(String idTiket) {
    for (final ticket in generatedTickets) {
      if (ticket.idTiket == idTiket) {
        return ticket;
      }
    }
    return null;
  }
}