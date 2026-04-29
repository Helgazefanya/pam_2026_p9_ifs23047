import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

// Mengimpor provider yang sudah disesuaikan namanya
import '../../providers/pastry_provider.dart';
import '../../core/theme/theme_notifier.dart';

class PastryScreen extends StatefulWidget {
  @override
  State<PastryScreen> createState() => _PastryScreenState();
}

class _PastryScreenState extends State<PastryScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // Logika tetap dipertahankan: Tunggu frame selesai sebelum fetch data [: 710-712]
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PastryProvider>().fetchPastries();
    });

    // Infinite scroll logic tetap dipertahankan [: 715-726]
    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        context.read<PastryProvider>().fetchPastries();
      }
    });
  }

  String formatDate(String date) {
    try {
      final parsed = DateTime.parse(date).toLocal();
      return DateFormat("dd MMM yyyy, HH:mm").format(parsed); // [: 734-737]
    } catch (e) {
      return date;
    }
  }

  void showGenerateDialog() {
    final themeController = TextEditingController();
    final totalController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false, // User tidak bisa menutup saat loading [: 760]
      builder: (dialogContext) {
        return Consumer<PastryProvider>(
          builder: (context, provider, _) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), // [: 767-769]
              title: Text("✨ Generate Pastry"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: themeController,
                    decoration: InputDecoration(
                      labelText: "Tema Pastry (Misal: Croissant)",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), // [: 798-801]
                    ),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: totalController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Total",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), // [: 821-825]
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: provider.isGenerating ? null : () => Navigator.pop(dialogContext), // [: 852-855]
                  child: Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: provider.isGenerating
                      ? null
                      : () async {
                    await provider.generate(
                      themeController.text,
                      int.parse(totalController.text), // [: 861-863]
                    );
                    Navigator.pop(dialogContext); // [: 867]
                  },
                  child: provider.isGenerating
                      ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)), // [: 887-892]
                      SizedBox(width: 10),
                      Text("Generating..."),
                    ],
                  )
                      : Text("Generate"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PastryProvider>();
    final theme = context.watch<ThemeNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: Text("Helga Pastry Catalog", style: TextStyle(fontWeight: FontWeight.bold)), // [: 938-942]
        centerTitle: false, // [: 946]
        actions: [
          IconButton(icon: Icon(Icons.dark_mode), onPressed: theme.toggleTheme), // [: 950-954]
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: showGenerateDialog,
        icon: Icon(Icons.auto_awesome), // [: 970]
        label: Text("Generate"),
        backgroundColor: Color(0xFF6366F1), // Menggunakan indigo agar elegan [: 972]
        foregroundColor: Colors.white, // [: 973]
      ),
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(top: 8),
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.only(bottom: 120), // [: 1005]
              itemCount: provider.pastries.length + 1, // [: 1006]
              itemBuilder: (context, index) {
                if (index < provider.pastries.length) {
                  final item = provider.pastries[index];
                  final number = index + 1;

                  return Container(
                    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 10), // [: 1013-1014]
                    padding: EdgeInsets.all(18), // [: 1015]
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20), // [: 1017]
                      gradient: LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)]), // Tema ungu [: 1018-1021]
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 12, offset: Offset(0, 6)) // [: 1030-1035]
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("#$number", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)), // [: 1062-1068]
                            SizedBox(width: 8),

                            // Logika Expanded tetap dipertahankan untuk keamanan UI
                            Expanded(
                              child: Text(
                                formatDate(item.createdAt), // [: 1079]
                                style: TextStyle(color: Colors.white60, fontSize: 11), // [: 1080-1082]
                                textAlign: TextAlign.right,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Text(
                          item.text, // Deskripsi pastry
                          style: TextStyle(color: Colors.white, fontSize: 16, height: 1.5), // [: 1102-1106]
                        ),
                      ],
                    ),
                  );
                } else {
                  return provider.isLoading
                      ? Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [CircularProgressIndicator(), SizedBox(height: 8), Text("Loading...")], // [: 1130-1134]
                    ),
                  )
                      : SizedBox(); // [: 1142]
                }
              },
            ),
          ),
          // Overlay loading saat generate [: 1156-1168]
          if (provider.isGenerating)
            Container(
              color: Colors.black.withValues(alpha: 0.3),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}