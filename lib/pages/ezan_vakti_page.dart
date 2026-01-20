import 'dart:convert';
import 'dart:async';
import 'package:dini_uygulama/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:dini_uygulama/services/api_service.dart';
import 'package:dini_uygulama/utils/local_storage_service.dart';

class EzanVaktiPage extends StatefulWidget {
  const EzanVaktiPage({super.key});

  @override
  State<EzanVaktiPage> createState() => _EzanVaktiPageState();
}

class _EzanVaktiPageState extends State<EzanVaktiPage> {
  final NotificationService _notificationService = NotificationService();
  final ApiService _apiService = ApiService();
  final LocalStorageService _localStorage = LocalStorageService();
  Timer? _timer;

  Map<String, dynamic>? _bugununVakti;
  String _locationDisplay = "";
  String _statusMessage = "Veriler yükleniyor...";
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeAndLoad();
    _notificationService.init();

    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      // dakikada bi bildirimi güncellicez
      _updateStickyNotification();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  //sıradaki ezan saatini hesaplayıp
  String _calculateNextPrayerStatus(Map<String, dynamic> vakitler) {
    final now = DateTime.now();

    final orderedVakits = [
      'Imsak',
      'Gunes',
      'Ogle',
      'Ikindi',
      'Aksam',
      'Yatsi',
    ];

    for (var vakitAdi in orderedVakits) {
      String timeStr = vakitler[vakitAdi];
      final parts = timeStr.split(':');

      DateTime vakitTime = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );
      if (vakitTime.isAfter(now)) {
        Duration diff = vakitTime.difference(now);
        String hour = diff.inHours > 0 ? "${diff.inHours} sa " : "";
        String minute = "${diff.inMinutes % 60} dk";

        return "$vakitAdi vaktine $hour$minute kaldı";
      }
    }

    // Eğer döngü bittiyse yani yatsıdan sonra...
    return "Hayırlı Geceler";
  }

  void _updateStickyNotification() {
    if (_bugununVakti == null) return;

    String dynamicTitle = _calculateNextPrayerStatus(_bugununVakti!);

    _notificationService.showStickyNotification(
      _bugununVakti!,
      dynamicTitle,
      "",
    );
  }

  Future<void> _initializeAndLoad() async {
    await _notificationService.init();

    try {
      await _checkPermissionsSequence();
    } catch (e) {
      print("İzin hatası: $e");
    }
    _loadData();
  }

  // Konum ve Bildirim iznini sırayla isteyen fonksiyon
  Future<void> _checkPermissionsSequence() async {
    // önce Konum Servisi açık mı?
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {}

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    await _notificationService.requestPermissions();
  }

  DateTime _parseDate(String dateStr) {
    final parts = dateStr.split('.');
    return DateTime(
      int.parse(parts[2]),
      int.parse(parts[1]),
      int.parse(parts[0]),
    );
  }

  void _setupNotifications(List<dynamic> allTimes) async {
    await _notificationService.cancelAll();
    int notificationId = 0;
    final now = DateTime.now();

    Map<String, dynamic>? todayVakitler;

    for (var dayData in allTimes) {
      String dateStr = dayData['MiladiTarihKisa'];
      DateTime dayDate = _parseDate(dateStr);

      if (dayDate.isBefore(DateTime(now.year, now.month, now.day))) continue;

      Map<String, String> vakitler = {
        'Imsak': dayData['Imsak'],
        'Gunes': dayData['Gunes'],
        'Ogle': dayData['Ogle'],
        'Ikindi': dayData['Ikindi'],
        'Aksam': dayData['Aksam'],
        'Yatsi': dayData['Yatsi'],
      };

      if (dayDate.year == now.year &&
          dayDate.month == now.month &&
          dayDate.day == now.day) {
        todayVakitler = vakitler;
      }

      vakitler.forEach((vakitAdi, saatStr) {
        final timeParts = saatStr.split(':');
        DateTime scheduledTime = DateTime(
          dayDate.year,
          dayDate.month,
          dayDate.day,
          int.parse(timeParts[0]),
          int.parse(timeParts[1]),
        );

        if (scheduledTime.isAfter(now)) {
          _notificationService.schedulePrayerAlarm(
            notificationId++,
            scheduledTime,
            'ezan',
            '$vakitAdi Vakti Girdi',
            'Haydi Namaza!',
          );
        }
        // 45 dk kala bildirim
        DateTime reminderTime = scheduledTime.subtract(
          const Duration(minutes: 45),
        );
        if (reminderTime.isAfter(now)) {
          _notificationService.schedulePrayerAlarm(
            notificationId++,
            reminderTime,
            'ezan',
            '$vakitAdi Vaktine 45 dk Kaldı',
            'Hazırlanma vakti.',
          );
        }
      });
    }

    if (todayVakitler != null) {
      _updateStickyNotification(); // Dinamik bildirim fonksiyonunu çağırıyoruz
    }
  }

  //apiye isteği attığımız yer
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final lastFetch = await _localStorage.loadLastFetchTimestamp();

      if (lastFetch != null &&
          DateTime.now()
                  .difference(DateTime.fromMillisecondsSinceEpoch(lastFetch))
                  .inDays <
              1) {
        final cachedData = await _localStorage.loadPrayerTimes();
        if (cachedData != null) {
          List<dynamic> parsedList = jsonDecode(cachedData);
          _locationDisplay = "Kayıtlı Konum";

          _finishLoading(parsedList);
          return;
        }
      }

      setState(() {
        _statusMessage = 'Konum alınıyor...';
      });
      await _fetchedDataFromApi();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _statusMessage = 'Hata: ${e.toString()}';
        });
      }
    }
  }

  Future<void> _fetchedDataFromApi() async {
    Position position = await _determinePosition();

    setState(() {
      _statusMessage = "Adres çözümleniyor...";
    });

    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );
    if (placemarks.isEmpty) throw Exception("Adres bulunamadı.");

    Placemark place = placemarks[0];
    String country = place.country ?? '';
    String city = place.administrativeArea ?? '';
    String district = place.subAdministrativeArea ?? '';

    _locationDisplay = "$district, $city";

    setState(() {
      _statusMessage = 'Veriler indiriliyor...';
    });

    String districtId = await _apiService.getDistrictIdFromLocation(
      country,
      city,
      district,
    );
    String prayerTimesJson = await _apiService.getPrayerTimes(districtId);

    await _localStorage.savePrayerTimes(prayerTimesJson);
    await _localStorage.saveLastFetchTimestamp();

    _finishLoading(jsonDecode(prayerTimesJson));
  }

  void _finishLoading(List<dynamic> allTimes) {
    if (!mounted) return;

    final now = DateTime.now();
    final bugununTarihi =
        "${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}";

    final bulunanVakit = allTimes.firstWhere(
      (vakit) => vakit['MiladiTarihKisa'] == bugununTarihi,
      orElse: () => null,
    );

    setState(() {
      _bugununVakti = bulunanVakit;
      _isLoading = false;
      if (bulunanVakit == null) {
        _hasError = true;
        _statusMessage = "Bugünün verisi bulunamadı.";
      } else {
        _setupNotifications(allTimes);
        _updateStickyNotification();
      }
    });
  }

  Future<Position> _determinePosition() async {
    // İzinler zaten başta istendi ama garanti olsun diye kontrol ediyoruz
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return Future.error('Konum servisi kapalı.');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied)
        return Future.error('Konum izni reddedildi.');
    }
    if (permission == LocationPermission.deniedForever)
      return Future.error('Konum izni kalıcı reddedildi.');

    return await Geolocator.getCurrentPosition(
      timeLimit: const Duration(seconds: 10),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text(_statusMessage),
          ],
        ),
      );
    }

    // Hata durumu
    if (_hasError || _bugununVakti == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 50, color: Colors.red),
            const SizedBox(height: 20),
            Text(_statusMessage, textAlign: TextAlign.center),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _initializeAndLoad, //tekrar denemek için
              icon: const Icon(Icons.refresh),
              label: const Text("Tekrar Dene"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 15,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          // Arkaplan
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/background.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.3)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Text(
                        _locationDisplay,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              blurRadius: 10,
                              color: Colors.black,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    buildPrayerTimesCard(_bugununVakti!),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPrayerTimesCard(Map<String, dynamic> vakit) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Card(
        color: Colors.white.withOpacity(0.9),
        elevation: 4.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                vakit['MiladiTarihUzun'],
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Colors.teal.shade700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                vakit['HicriTarihUzun'],
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const Divider(height: 30, thickness: 1),
              _buildVakitSatiri('İmsak', vakit['Imsak']),
              _buildVakitSatiri('Güneş', vakit['Gunes']),
              _buildVakitSatiri('Öğle', vakit['Ogle']),
              _buildVakitSatiri('İkindi', vakit['Ikindi']),
              _buildVakitSatiri('Akşam', vakit['Aksam']),
              _buildVakitSatiri('Yatsı', vakit['Yatsi']),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVakitSatiri(String vakitAdi, String saat) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(vakitAdi, style: const TextStyle(fontSize: 18)),
          Text(
            saat,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
