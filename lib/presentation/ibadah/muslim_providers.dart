import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_compass_v2/flutter_compass_v2.dart';
import 'package:geolocator/geolocator.dart';
import 'package:muslim_core/muslim_core.dart';

class WalsanLocationProvider extends MuslimLocationProvider {
  const WalsanLocationProvider(this.readPosition);

  final Future<Position> Function() readPosition;

  @override
  Future<MuslimCoordinates> current() async {
    try {
      final position = await readPosition();
      return MuslimCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (error) {
      throw MuslimCoreException(_pesanLokasi(error));
    }
  }

  String _pesanLokasi(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('disabled')) {
      return 'Layanan lokasi tidak aktif, nyalakan lokasi perangkat';
    }
    if (text.contains('permanently denied')) {
      return 'Izin lokasi ditolak permanen, buka dari pengaturan perangkat';
    }
    if (text.contains('denied')) {
      return 'Izin lokasi ditolak';
    }
    return 'Lokasi perangkat tidak bisa dibaca';
  }
}

class WalsanCompassProvider extends MuslimCompassProvider {
  const WalsanCompassProvider();

  @override
  Stream<double> headingStream() {
    if (kIsWeb) {
      return Stream<double>.error(
        const MuslimCoreException(
          'Browser tidak punya sensor kompas, arah kiblat tidak bisa dihitung',
        ),
      );
    }
    final events = FlutterCompass.events;
    if (events == null) {
      return Stream<double>.error(
        const MuslimCoreException(
          'Sensor kompas tidak tersedia di perangkat ini',
        ),
      );
    }
    return events.map((event) => event.heading ?? 0);
  }
}
