// lib/pages/kuran_page.dart

import 'package:flutter/material.dart';
import 'package:dini_uygulama/services/database_helper.dart';
import 'package:dini_uygulama/pages/ayah_detail_page.dart';

class KuranPage extends StatefulWidget {
  const KuranPage({super.key});

  @override
  State<KuranPage> createState() => _KuranPageState();
}

class _KuranPageState extends State<KuranPage> {
  List<Map<String, dynamic>> _surahs = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSurahs();
  }

  Future<void> _fetchSurahs() async {
    try {
      final data = await DatabaseHelper.instance.getSurahs();
      setState(() {
        _surahs = data;
        _isLoading = false;
      });
    } catch (e) {
      print('HATAAAAAAAAAAAAAAAAAAAA: Sureler Çekilirken bi sorun oldu');
      print('hatanın detayı: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _surahs.length,
              itemBuilder: (context, index) {
                final surah = _surahs[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.teal.shade100,
                      child: Text(
                        surah['surah_no'].toString(),
                        style: TextStyle(color: Colors.teal.shade800),
                      ),
                    ),
                    title: Text(
                      surah['surah_name_en'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Revelation: ${surah['place_of_revelation']}',
                    ),
                    trailing: Text(
                      surah['surah_name_ar'],
                      style: const TextStyle(fontFamily: 'Amiri', fontSize: 18),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AyahDetailPage(
                            surahNo: surah['surah_no'],
                            surahName: surah['surah_name_en'],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
