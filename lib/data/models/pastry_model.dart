class Pastry {
  final int id;
  final String text; // Digunakan untuk menyimpan deskripsi atau nama pastry
  final String createdAt;

  Pastry({
    required this.id,
    required this.text,
    required this.createdAt,
  });

  // Factory constructor untuk memetakan JSON dari backend ke objek Pastry
  factory Pastry.fromJson(Map<String, dynamic> json) {
    return Pastry(
      id: json['id'], // ID unik dari database [: 521]
      text: json['text'], // Deskripsi menu pastry [: 523]
      createdAt: json['created_at'], // Waktu pembuatan/input data [: 525]
    );
  }
}