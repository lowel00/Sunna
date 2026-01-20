// lib/pages/ayah_detail_page.dart

import 'package:flutter/material.dart';
import 'package:dini_uygulama/services/database_helper.dart';

class AyahDetailPage extends StatefulWidget {
  final int surahNo;
  final String surahName;

  const AyahDetailPage({
    super.key,
    required this.surahNo,
    required this.surahName,
  });

  @override
  State<AyahDetailPage> createState() => _AyahDetailPageState();
}

class _AyahDetailPageState extends State<AyahDetailPage> {
  List<Map<String, dynamic>> _ayahs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAyahs();
  }

  Future<void> _fetchAyahs() async {
    final data = await DatabaseHelper.instance.getAyahsOfSurah(widget.surahNo);
    setState(() {
      _ayahs = data;
      _isLoading = false;
    });
  }

  String _toArabicNumber(int number) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number
        .toString()
        .split('')
        .map((char) {
          return arabicDigits[int.parse(char)];
        })
        .join('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: _ayahs.length,
              itemBuilder: (context, index) {
                final ayah = _ayahs[index];

                String rawArabicText = ayah['ayah_ar'];
                int ayahNumber = ayah['ayah_no_surah'];

                String cleanArabicText = rawArabicText.startsWith('﴿')
                    ? rawArabicText
                          .substring(rawArabicText.indexOf('﴾') + 1)
                          .trim()
                    : rawArabicText;

                String manualAyahNumber = " (${_toArabicNumber(ayahNumber)})";

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8.0,
                    vertical: 12.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RichText(
                        textAlign: TextAlign.right,
                        text: TextSpan(
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 22,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                          children: <TextSpan>[
                            TextSpan(text: cleanArabicText),
                            TextSpan(
                              text: manualAyahNumber,
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${ayah['ayah_en']}',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade700,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
