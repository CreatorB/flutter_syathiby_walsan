import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_core/muslim_core.dart';
import 'package:rabbaanii_portal/models/muslim/walsan_prayer_time_source.dart';
import 'package:rabbaanii_portal/utils/response_interceptor.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.responses);

  final Map<String, Map<String, dynamic>> responses;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final body = responses[options.path] ?? const <String, dynamic>{};
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _buildDio(_FakeAdapter adapter) {
  final dio = Dio();
  dio.interceptors.add(ResponseInterceptor());
  dio.httpClientAdapter = adapter;
  return dio;
}

Map<String, dynamic> jadwalResponse() {
  return <String, dynamic>{
    'errCode': '01',
    'data': <String, dynamic>{
      'tanggal_masehi': '2026-12-28',
      'kota': 'Cileungsi, Kabupaten Bogor',
      'wilayah': <String, dynamic>{
        'provinsi': 'Jawa Barat',
        'kabkota': 'Kab. Bogor',
      },
      'hijriyah': <String, dynamic>{'formatted': '19 Rajab 1448 H'},
      'prayer_times': <String, dynamic>{
        'subuh': '04:16',
        'dzuhur': '11:58',
        'ashar': '15:24',
        'maghrib': '18:12',
        'isya': '19:28',
      },
      'next_prayer': <String, dynamic>{
        'name': 'Dzuhur',
        'countdown_seconds': 3341,
      },
    },
  };
}

void main() {
  test('jadwal hari ini dipetakan ke PrayerSchedule', () async {
    final adapter = _FakeAdapter(<String, Map<String, dynamic>>{
      'prayer/today.php': jadwalResponse(),
    });
    final source = WalsanPrayerTimeSource(_buildDio(adapter));

    final schedule = await source.fetchSchedule();

    expect(schedule.locationName, 'Cileungsi, Kabupaten Bogor');
    expect(schedule.province, 'Jawa Barat');
    expect(schedule.gregorianDate, '2026-12-28');
    expect(schedule.hijriDate, '19 Rajab 1448 H');
    expect(schedule.times['subuh'], '04:16');
    expect(schedule.times['isya'], '19:28');
    expect(schedule.nextPrayerName, 'Dzuhur');
    expect(schedule.nextPrayerCountdown, const Duration(seconds: 3341));
  });

  test('wilayah terpilih dikirim sebagai pasangan provinsi dan kabkota', () async {
    final adapter = _FakeAdapter(<String, Map<String, dynamic>>{
      'prayer/today.php': jadwalResponse(),
    });
    final source = WalsanPrayerTimeSource(_buildDio(adapter));

    await source.fetchSchedule(
      location: const PrayerLocation(
        region: PrayerRegion(id: 'Jawa Barat|Kota Bogor', name: 'Kota Bogor'),
      ),
    );

    expect(adapter.requests.last.queryParameters, <String, dynamic>{
      'provinsi': 'Jawa Barat',
      'kabkota': 'Kota Bogor',
    });
  });

  test('daftar provinsi diambil dari API wilayah', () async {
    final adapter = _FakeAdapter(<String, Map<String, dynamic>>{
      'prayer/wilayah.php': <String, dynamic>{
        'errCode': '01',
        'data': <String, dynamic>{
          'provinsi': <Map<String, dynamic>>[
            <String, dynamic>{'provinsi': 'Jawa Barat', 'jumlah_kabkota': 27},
            <String, dynamic>{'provinsi': 'Bali', 'jumlah_kabkota': 9},
          ],
        },
      },
    });
    final source = WalsanPrayerTimeSource(_buildDio(adapter));

    final regions = await source.fetchRegions();

    expect(regions.map((region) => region.name), <String>['Jawa Barat', 'Bali']);
    expect(regions.first.id, 'Jawa Barat');
  });

  test('daftar kabupaten menyimpan provinsi dan kabupaten dalam satu id', () async {
    final adapter = _FakeAdapter(<String, Map<String, dynamic>>{
      'prayer/wilayah.php': <String, dynamic>{
        'errCode': '01',
        'data': <String, dynamic>{
          'provinsi': 'Jawa Barat',
          'kabkota': <String>['Kota Bogor', 'Kab. Bogor'],
        },
      },
    });
    final source = WalsanPrayerTimeSource(_buildDio(adapter));

    final subRegions = await source.fetchSubRegions(
      const PrayerRegion(id: 'Jawa Barat', name: 'Jawa Barat'),
    );

    expect(subRegions.first.id, 'Jawa Barat|Kota Bogor');
    expect(subRegions.first.name, 'Kota Bogor');
    expect(adapter.requests.last.queryParameters, <String, dynamic>{
      'provinsi': 'Jawa Barat',
    });
  });

  test('respons error dari server dilempar sebagai exception', () async {
    final adapter = _FakeAdapter(<String, Map<String, dynamic>>{
      'prayer/today.php': <String, dynamic>{'errCode': '02', 'msg': 'gagal'},
    });
    final source = WalsanPrayerTimeSource(_buildDio(adapter));

    expect(source.fetchSchedule(), throwsA(isA<DioException>()));
  });
}
