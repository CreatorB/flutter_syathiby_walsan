import 'package:dio/dio.dart';
import 'package:muslim_core/muslim_core.dart';

class WalsanPrayerTimeSource extends PrayerRegionSource {
  const WalsanPrayerTimeSource(this.dio);

  final Dio dio;

  @override
  String get locationLabel => 'Wilayah Ma\'had';

  @override
  Future<PrayerSchedule> fetchSchedule({PrayerLocation? location}) async {
    final region = location?.region;
    final query = <String, dynamic>{};
    if (region != null) {
      final bagian = region.id.split('|');
      query['provinsi'] = bagian.first;
      if (bagian.length > 1) {
        query['kabkota'] = bagian[1];
      }
    }
    final data = await _ambil('prayer/today.php', query);
    final waktu = _peta(data['prayer_times']);
    final berikutnya = _peta(data['next_prayer']);
    final wilayah = _peta(data['wilayah']);
    final hijriah = _peta(data['hijriyah']);
    final detik = berikutnya['countdown_seconds'];
    return PrayerSchedule(
      locationName: '${data['kota'] ?? ''}',
      province: '${wilayah['provinsi'] ?? ''}',
      gregorianDate: '${data['tanggal_masehi'] ?? ''}',
      hijriDate: '${hijriah['formatted'] ?? ''}',
      times: waktu.map((key, value) => MapEntry(key, '$value')),
      nextPrayerName: berikutnya['name']?.toString(),
      nextPrayerCountdown: detik is int
          ? Duration(seconds: detik)
          : (detik == null
              ? null
              : Duration(seconds: int.tryParse('$detik') ?? 0)),
    );
  }

  @override
  Future<List<PrayerRegion>> fetchRegions() async {
    final data = await _ambil('prayer/wilayah.php', null);
    final daftar = data['provinsi'];
    if (daftar is! List) return const <PrayerRegion>[];
    return daftar
        .whereType<Map>()
        .map((item) => '${item['provinsi'] ?? ''}')
        .where((nama) => nama.isNotEmpty)
        .map((nama) => PrayerRegion(id: nama, name: nama))
        .toList(growable: false);
  }

  @override
  Future<List<PrayerRegion>> fetchSubRegions(PrayerRegion region) async {
    final data = await _ambil('prayer/wilayah.php', {'provinsi': region.id});
    final daftar = data['kabkota'];
    if (daftar is! List) return const <PrayerRegion>[];
    return daftar
        .map((item) => '$item'.trim())
        .where((nama) => nama.isNotEmpty)
        .map((nama) => PrayerRegion(id: '${region.id}|$nama', name: nama))
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> _ambil(
    String path,
    Map<String, dynamic>? query,
  ) async {
    final response = await dio.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
      options: Options(receiveTimeout: const Duration(seconds: 10)),
    );
    final data = response.data;
    if (data == null || data.isEmpty) {
      throw const PrayerSourceException('Jadwal sholat tidak bisa diambil');
    }
    return data;
  }

  Map<String, dynamic> _peta(Object? value) {
    if (value is Map) {
      return value.map((key, item) => MapEntry('$key', item));
    }
    return const <String, dynamic>{};
  }
}
