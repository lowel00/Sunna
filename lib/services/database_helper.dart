// lib/services/database_helper.dart

import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  // Veritabanı dosyalarının adlarını sabit olarak tanımlıyoruz.
  // Bu, kodun içinde yazım hatası yapmamızı engeller.
  static const _quranDbName = "quran.db";
  static const _hadithDbName = "hadith.db";

  // Bu sınıfın dışarıdan yeniden oluşturulmasını engelliyoruz (Singleton başlangıcı).
  DatabaseHelper._privateConstructor();
  // Uygulamanın her yerinden bu sınıfa erişmek için kullanılacak tek bir örnek (instance) oluşturuyoruz.
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  // Her veritabanı için ayrı bir bağlantı nesnesi tutuyoruz.
  // Bu, bağlantıların karışmasını önler.
  static Database? _quranDatabase;
  static Database? _hadithDatabase;

  // KUR'AN VERİTABANI İÇİN BAĞLANTI ALMA FONKSİYONU
  // Diğer dosyalar Kur'an veritabanına erişmek istediğinde bu fonksiyonu çağıracak.
  Future<Database> get quranDatabase async {
    // Eğer bağlantı daha önce kurulduysa, var olanı direkt döndür.
    if (_quranDatabase != null) return _quranDatabase!;
    // Eğer bağlantı yoksa, kurma işlemini (_initDatabase) başlat.
    _quranDatabase = await _initDatabase(_quranDbName);
    return _quranDatabase!;
  }

  // HADİS VERİTABANI İÇİN BAĞLANTI ALMA FONKSİYONU
  // Diğer dosyalar Hadis veritabanına erişmek istediğinde bu fonksiyonu çağıracak.
  Future<Database> get hadithDatabase async {
    if (_hadithDatabase != null) return _hadithDatabase!;
    _hadithDatabase = await _initDatabase(_hadithDbName);
    return _hadithDatabase!;
  }

  // Bu özel (private) fonksiyon, hangi veritabanını başlatacağını parametre olarak alır.
  // Hem Kur'an hem de Hadis veritabanını kurmak için aynı fonksiyonu kullanırız,
  // bu da kod tekrarını önler.
  Future<Database> _initDatabase(String dbName) async {
    // Telefonun hafızasında, uygulamanın dosyalarını saklayabileceği güvenli bir klasör yolu bul.
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    // Bulunan yola, bizim veritabanı dosyamızın adını ekleyerek tam bir yol oluştur.
    String path = join(documentsDirectory.path, dbName);

    // O yolda bizim veritabanımız zaten var mı diye kontrol et.
    if (await databaseExists(path)) {
      print("$dbName veritabanı zaten mevcut. Kopyalamaya gerek yok.");
      // Varsa, direkt o dosyayı aç ve kullanıma hazır hale getir.
      return await openDatabase(path);
    }

    // Eğer veritabanı yoksa (uygulama ilk kez açılıyorsa),
    // assets klasörümüzdeki şablonu kopyalama işlemini başlat.
    print("$dbName veritabanı bulunamadı. Assets klasöründen kopyalanıyor...");
    try {
      // Assets'ten dosyayı byte olarak oku.
      ByteData data = await rootBundle.load(join("assets", dbName));
      List<int> bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );

      // Okunan byte'ları telefonun hafızasındaki yeni dosyaya yaz.
      await File(path).writeAsBytes(bytes, flush: true);
      print("$dbName veritabanı başarıyla kopyalandı.");
    } catch (e) {
      print("$dbName veritabanı kopyalanırken hata oluştu: $e");
    }

    // Kopyalama işlemi bittikten sonra, yeni oluşturulan veritabanını aç ve döndür.
    return await openDatabase(path);
  }

  // --- KUR'AN SORGULARI ---
  // (Bu fonksiyonları daha önce eklemiştik, onlar burada kalacak.)
  Future<List<Map<String, dynamic>>> getSurahs() async {
    Database db = await quranDatabase;
    final List<Map<String, dynamic>> surahs = await db.rawQuery('''
      SELECT 
        surah_no, 
        surah_name_en, 
        surah_name_ar, 
        place_of_revelation
      FROM quran 
      GROUP BY surah_no
      ORDER BY surah_no ASC
    ''');
    return surahs;
  }

  Future<List<Map<String, dynamic>>> getAyahsOfSurah(int surahNo) async {
    Database db = await quranDatabase;
    final List<Map<String, dynamic>> ayahs = await db.query(
      'quran',
      where: 'surah_no = ?',
      whereArgs: [surahNo],
      orderBy: 'ayah_no_surah ASC',
    );
    return ayahs;
  }

  // --- HADİS SORGULARI BURAYA EKLENECEK ---
  Future<List<Map<String, dynamic>>> getHadithSources() async {
    // Önce hadis veritabanına bağlanıyoruz.
    Database db = await hadithDatabase;

    // 'DISTINCT' komutu, 'source' sütunundaki tekrar eden değerleri (binlerce "Sahih Buhari" gibi)
    // eleyerek bize her kaynaktan sadece BİR TANE getirmesini sağlar.
    final List<Map<String, dynamic>> sources = await db.query(
      'hadith',
      distinct: true,
      columns: ['source'],
    );

    return sources;
  }

  Future<List<Map<String, dynamic>>> getHadithsBySource(
    String sourceName,
  ) async {
    Database db = await hadithDatabase;

    // where: 'source = ?' -> "sadece source sütunu belirli bir değere eşit olan satırları getir"
    // whereArgs: [sourceName] -> '?' yerine hangi değeri koyacağını belirtir.
    final List<Map<String, dynamic>> hadiths = await db.query(
      'hadith',
      where: 'source = ?',
      whereArgs: [sourceName],
    );

    return hadiths;
  }

  Future<Map<String, dynamic>?> getRandomHadith() async {
    Database db = await hadithDatabase;

    // ORDER BY RANDOM() LIMIT 1: Bu SQL komutu, tablodaki tüm satırları
    // rastgele bir sıraya sokar ve bu rastgele sıranın en üstündeki
    // BİR TANE satırı seçer. Bu, rastgele bir kayıt almanın en verimli yoludur.
    final List<Map<String, dynamic>> result = await db.query(
      'hadith',
      orderBy: 'RANDOM()',
      limit: 1,
    );

    // Eğer sonuç geldiyse (liste boş değilse), ilk ve tek elemanı döndür.
    if (result.isNotEmpty) {
      return result.first;
    }

    // Eğer veritabanı boşsa veya bir hata olursa, null döndür.
    return null;
  }
}
