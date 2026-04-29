import 'package:flutter/material.dart';
import '../data/models/pastry_model.dart';
import '../data/services/pastry_service.dart';

class PastryProvider extends ChangeNotifier {
  // Menggunakan tipe data Pastry yang sudah kita buat sebelumnya [: 596]
  List<Pastry> pastries = [];
  int page = 1; // [: 598]
  bool isLoading = false; // [: 600]
  bool hasMore = true; // [: 602]
  bool isGenerating = false; // [: 607]

  // Fungsi untuk mengambil data pastry dari server [: 610]
  Future<void> fetchPastries() async {
    if (isLoading || !hasMore) return; // [: 612]

    isLoading = true;
    notifyListeners(); // [: 617]

    try {
      // Memanggil PastryService yang sudah disesuaikan [: 620]
      final result = await PastryService.getPastries(page);
      List data = result["data"]; // [: 623]

      if (data.isEmpty) {
        hasMore = false; // [: 628]
      } else {
        // Memetakan data JSON menjadi objek Pastry [: 632-636]
        pastries.addAll(
          data.map((e) => Pastry.fromJson(e)).toList(),
        );
        page++; // [: 638]
      }
    } catch (e) {
      debugPrint("Error fetching pastries: $e");
    } finally {
      isLoading = false;
      notifyListeners(); // [: 645]
    }
  }

  // Fungsi untuk men-generate menu pastry baru menggunakan AI [: 650]
  Future<void> generate(String theme, int total) async {
    isGenerating = true;
    notifyListeners(); // [: 666]

    try {
      // Memerintahkan backend untuk generate data baru [: 668]
      await PastryService.generatePastries(theme, total);

      // Reset data lokal agar daftar diperbarui dari awal [: 669-671]
      pastries.clear();
      page = 1;
      hasMore = true;

      // Ambil data terbaru setelah berhasil generate [: 672]
      await fetchPastries();
    } catch (e) {
      debugPrint("Error generating pastries: $e");
    } finally {
      isGenerating = false;
      notifyListeners(); // [: 675]
    }
  }
}