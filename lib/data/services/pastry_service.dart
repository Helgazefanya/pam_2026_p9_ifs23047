import 'dart:convert'; // [: 532]
import 'package:http/http.dart' as http; // [: 533]
import '../../core/constants/api_constants.dart'; // [: 536]

class PastryService {
  // Fungsi untuk mengambil daftar pastry dengan paginasi [: 540]
  static Future<Map<String, dynamic>> getPastries(int page) async {
    final response = await http.get(
      Uri.parse("${ApiConstants.pastries}?page=$page&per_page=10"), // [: 543-544]
    );

    if (response.statusCode == 200) { // [: 549]
      return jsonDecode(response.body); // [: 551]
    } else {
      throw Exception("Failed to load pastry data"); // [: 555]
    }
  }

  // Fungsi untuk memerintahkan AI menghasilkan menu pastry baru [: 565]
  static Future<void> generatePastries(String theme, int total) async {
    final response = await http.post(
      Uri.parse(ApiConstants.generate), // [: 566]
      headers: {"Content-Type": "application/json"}, // [: 567]
      body: jsonEncode({ // [: 569]
        "theme": theme, // [: 571]
        "total": total // [: 573]
      }),
    );

    if (response.statusCode != 200) { // [: 580]
      throw Exception("Failed to generate pastry data"); // [: 582]
    }
  }
}