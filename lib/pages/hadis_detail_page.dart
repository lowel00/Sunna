// lib/pages/hadis_detail_page.dart

import 'package:flutter/material.dart';
import 'package:dini_uygulama/services/database_helper.dart';

class HadisDetailPage extends StatefulWidget {
  final String sourceName;

  const HadisDetailPage({super.key, required this.sourceName});

  @override
  State<HadisDetailPage> createState() => _HadisDetailPageState();
}

class _HadisDetailPageState extends State<HadisDetailPage> {
  List<Map<String, dynamic>> _hadiths = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchHadiths();
  }

  Future<void> _fetchHadiths() async {
    final data = await DatabaseHelper.instance.getHadithsBySource(
      widget.sourceName,
    );
    if (mounted) {
      setState(() {
        _hadiths = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.sourceName),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _hadiths.length,
              itemBuilder: (context, index) {
                final hadith = _hadiths[index];
                final hadithText =
                    hadith['text_en'] as String? ??
                    'Hadith text not available.';

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Chapter: ${hadith['chapter']}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.teal.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          hadithText,
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade800,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
