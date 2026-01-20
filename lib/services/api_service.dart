import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dini_uygulama/utils/string_extensions.dart';

class ApiService {
  final String _baseUrl = 'https://ezanvakti.emushaf.net';

  Future<String> getDistrictIdFromLocation(
    String country,
    String city,
    String district,
  ) async {
    try {
      // 1. Ülke
      final responseCountries = await http.get(Uri.parse('$_baseUrl/ulkeler'));
      if (responseCountries.statusCode != 200)
        throw Exception('Ülkeler alınamadı');
      final List<dynamic> countries = jsonDecode(responseCountries.body);

      final String simpleCountry = country.toSimpleEnglishChars();

      final countryData = countries.firstWhere((c) {
        final String apiCountryEn = (c['UlkeAdiEn'] as String? ?? '')
            .toSimpleEnglishChars();
        final String apiCountryTr = (c['UlkeAdi'] as String? ?? '')
            .toSimpleEnglishChars();
        return apiCountryEn == simpleCountry || apiCountryTr == simpleCountry;
      }, orElse: () => null);

      if (countryData == null) throw Exception('Ülke bulunamadı: $country');
      final String countryId = countryData['UlkeID'];

      // 2. Şehir
      final responseCities = await http.get(
        Uri.parse('$_baseUrl/sehirler/$countryId'),
      );
      if (responseCities.statusCode != 200)
        throw Exception('Şehirler alınamadı');
      final List<dynamic> cities = jsonDecode(responseCities.body);

      final String simpleCity = city.toSimpleEnglishChars();

      final cityData = cities.firstWhere((c) {
        final String apiCityEn = (c['SehirAdiEn'] as String? ?? '')
            .toSimpleEnglishChars();
        final String apiCityTr = (c['SehirAdi'] as String? ?? '')
            .toSimpleEnglishChars();
        return apiCityEn == simpleCity || apiCityTr == simpleCity;
      }, orElse: () => null);

      if (cityData == null) throw Exception('Şehir bulunamadı: $city');
      final String cityId = cityData['SehirID'];

      // 3. İlçe
      final responseDistricts = await http.get(
        Uri.parse('$_baseUrl/ilceler/$cityId'),
      );
      if (responseDistricts.statusCode != 200)
        throw Exception('İlçeler alınamadı');
      final List<dynamic> districts = jsonDecode(responseDistricts.body);

      final String simpleDistrict = district.toSimpleEnglishChars();

      var districtData = districts.firstWhere(
        (d) =>
            (d['IlceAdi'] as String? ?? '').toSimpleEnglishChars() ==
                simpleDistrict ||
            (d['IlceAdiEn'] as String? ?? '').toSimpleEnglishChars() ==
                simpleDistrict,
        orElse: () => null,
      );

      // Fall back. varsayılan atama burada
      if (districtData == null) {
        if (districts.isNotEmpty) {
          districtData = districts.first;
          print(
            "UYARI: '$district' ilçesi API listesinde bulunamadı. Varsayılan olarak '${districtData['IlceAdi']}' kullanılıyor.",
          );
        }
      }

      if (districtData == null) throw Exception('İlçe bulunamadı: $district');
      final String districtId = districtData['IlceID'];

      return districtId;
    } catch (e) {
      print('API Zinciri Hatası: $e');
      rethrow;
    }
  }

  //30 günlük tüm namaz vakitlerinin çekildiği yer
  Future<String> getPrayerTimes(String districtId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/vakitler/$districtId'),
      );
      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception("namaz vakitleri alınamadı.");
      }
    } catch (e) {
      print("Namaz Vakti Çekme Hatası: $e");
      rethrow;
    }
  }
}
