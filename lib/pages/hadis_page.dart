// lib/pages/hadis_page.dart

import 'package:flutter/material.dart';
import 'package:dini_uygulama/services/database_helper.dart';
import 'package:dini_uygulama/pages/hadis_detail_page.dart';

class HadisPage extends StatefulWidget {
  const HadisPage({super.key});

  @override
  State<HadisPage> createState() => _HadisPageState();
}

class _HadisPageState extends State<HadisPage> {
  List<Map<String, dynamic>> _sources = [];
  Map<String, dynamic>? _randomHadith;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPageData();
  }

  Future<void> _loadPageData() async {
    final results = await Future.wait([
      DatabaseHelper.instance.getHadithSources(),
      DatabaseHelper.instance.getRandomHadith(),
    ]);

    if (mounted) {
      setState(() {
        _sources = results[0] as List<Map<String, dynamic>>;
        _randomHadith = results[1] as Map<String, dynamic>?;
        _isLoading = false;
      });
    }
  }

  Widget _buildRandomHadithCard() {
    if (_randomHadith == null) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.all(12.0),
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Rastgele 1 Hadis",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.teal.shade800,
              ),
            ),
            const Divider(height: 20),
            Text(
              _randomHadith!['text_en'] as String? ?? 'Hadis metni bulunamadı.',
              style: const TextStyle(fontSize: 16),
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "- ${_randomHadith!['source']}",
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildRandomHadithCard(),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Text(
                    "Hadis Kitapları",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: _sources.length,
                    itemBuilder: (context, index) {
                      final source = _sources[index];
                      final sourceName =
                          source['source'] as String? ?? 'Bilinmeyen Kaynak';

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.teal.shade100,
                            child: Text(
                              sourceName.isNotEmpty ? sourceName[0] : '?',
                            ),
                          ),
                          title: Text(sourceName),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    HadisDetailPage(sourceName: sourceName),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
