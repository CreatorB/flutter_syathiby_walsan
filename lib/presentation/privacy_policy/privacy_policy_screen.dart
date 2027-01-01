import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const _lastUpdated = '1 Januari 2027 — Versi 2.0';
  static const _appName = 'Walsan — Rabbaanii Portal Syathiby';
  static const _developer =
      'Ma\'had Tahfizh Al-Qur\'an Al-Imam Asy-Syathiby, Cileungsi, Bogor';

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kebijakan Privasi'),
        backgroundColor: colorScheme.surface,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _HeaderCard(
                appName: _appName,
                lastUpdated: _lastUpdated,
                developer: _developer,
              ),
              const SizedBox(height: 24),
              const _Paragraph(
                'Ma\'had Tahfizh Al-Qur\'an Al-Imam Asy-Syathiby ("Ma\'had" atau '
                '"kami") adalah lembaga pendidikan tahfizh dan diniyyah jenjang '
                'SMP dan SMA yang beroperasi di Kp. Tengah, Cileungsi, Kabupaten '
                'Bogor, Jawa Barat 16820. Ma\'had bertindak sebagai pengendali '
                'data pribadi atas data yang dikumpulkan melalui layanan yang '
                'kami sediakan.',
              ),
              const _Section(
                number: '1',
                title: 'Layanan yang dicakup',
                children: [
                  _Paragraph('Kebijakan ini berlaku untuk:'),
                  _BulletList(
                    [
                      'Situs web syathiby.id.',
                      'Aplikasi Android Syathiby (id.syathiby.app) untuk tenaga '
                          'pengajar dan karyawan.',
                      'Aplikasi Android Walsan (walsan.syathiby.id) untuk wali '
                          'santri.',
                      'Versi web kedua aplikasi di aplikasi.syathiby.id/web dan '
                          'walsan.syathiby.id.',
                      'Portal pendaftaran PSB di psb.syathiby.id untuk calon '
                          'santri.',
                    ],
                    ordered: true,
                  ),
                ],
              ),
              const _Section(
                number: '2',
                title: 'Data yang kami kumpulkan',
                children: [
                  _Paragraph(
                    'a. Data yang Anda berikan sendiri. Nama lengkap, '
                    'NIP/NUPTD/NIS/NISN, NIK, nama orang tua atau wali dan '
                    'hubungan keluarga, alamat, nomor telepon dan WhatsApp, '
                    'alamat email, nama pengguna, kata sandi (disimpan dalam '
                    'bentuk ringkasan/hash, bukan sebagai teks biasa), foto '
                    'profil, berkas yang Anda unggah (misalnya foto KTP orang '
                    'tua atau bukti transfer), dan isian formulir seperti '
                    'permintaan izin, absensi, serta penilaian hafalan dan '
                    'dzikir.',
                  ),
                  _Paragraph(
                    'b. Data yang dikumpulkan otomatis. Model perangkat, merek '
                    'perangkat, versi sistem operasi, nama dan versi aplikasi, '
                    'platform, jenis perangkat (fisik atau emulator), bahasa '
                    'dan zona waktu perangkat, pengenal perangkat, token '
                    'notifikasi push, log galat aplikasi, waktu akses, dan '
                    'alamat IP. Walsan tidak mengirim pengenal perangkat, '
                    'sedangkan aplikasi staff mengirimkannya untuk keperluan '
                    'catatan keamanan.',
                  ),
                  _Paragraph('c. Data dari sensor dan izin perangkat.'),
                  _BulletList(
                    [
                      'Lokasi (GPS): dipakai saat absensi untuk memastikan '
                          'kehadiran berada di area sekolah pada jam yang '
                          'ditentukan. Mode absensi Wi-Fi dikenali dari '
                          'koordinat khusus yang dikombinasikan dengan '
                          'pemeriksaan alamat IP publik Anda, dan tidak '
                          'memakai nama jaringan (SSID).',
                      'Alamat IP publik: dikirim ke layanan pembacaan IP pihak '
                          'ketiga (ipify.org, ipapi.co, api.ip.sb) untuk '
                          'memeriksa apakah Anda berada di jaringan Wi-Fi '
                          'sekolah saat absensi. Alamat IP tersebut tidak '
                          'disimpan oleh layanan tersebut.',
                      'Kamera dan berkas galeri: dipakai bila Anda memilih '
                          'mengunggah foto berkas atau bukti. Mikrofon dipakai '
                          'hanya untuk rekaman yang Anda mulai sendiri.',
                      'Sidik jari atau biometrik (aplikasi staff): bila Anda '
                          'mengaktifkannya, biometrik hanya dipakai sebagai '
                          'konfirmasi lokal di perangkat Anda dan tidak '
                          'dikirim ke server.',
                      'Penyimpanan lokal aplikasi: menyimpan token sesi agar '
                          'Anda tidak perlu login ulang. Jika Anda memilih '
                          'opsi "ingat saya", kredensial login disimpan di '
                          'perangkat Anda agar tidak perlu mengetik ulang.',
                    ],
                    indent: 12,
                  ),
                  _Paragraph(
                    'd. Data kehadiran dan akademik. Catatan absensi (waktu, '
                    'metode, lokasi, alasan), izin keluar-masuk, transaksi '
                    'kantin, jadwal pelajaran, pengumuman, serta rekap '
                    'hafalan, dzikir, nilai, kesehatan, dan pelanggaran.',
                  ),
                ],
              ),
              const _Section(
                number: '3',
                title: 'Tujuan penggunaan data',
                children: [
                  _BulletList(
                    [
                      'Menyediakan, memelihara, dan meningkatkan layanan.',
                      'Memverifikasi kehadiran (absensi) dan menerapkan aturan '
                          'Ma\'had.',
                      'Memproses izin, penggantian kelas, dan layanan untuk '
                          'wali.',
                      'Mengirim pengumuman dan notifikasi penting.',
                      'Menjaga keamanan akun dan mencatat aktivitas penting.',
                      'Menyusun laporan administrasi dan rekap yang dibutuhkan '
                          'sekolah.',
                      'Meningkatkan kualitas aplikasi dan layanan.',
                    ],
                  ),
                ],
              ),
              const _Section(
                number: '4',
                title: 'Pihak ketiga',
                children: [
                  _Paragraph(
                    'Kami tidak menjual, menukar, atau menyewakan data pribadi '
                    'Anda. Data hanya dibagikan kepada:',
                  ),
                  _BulletList(
                    [
                      'Google: Firebase Cloud Messaging untuk notifikasi push, '
                          'Firebase Crashlytics untuk laporan galat aplikasi, '
                          'Google Maps untuk menampilkan peta lokasi, dan '
                          'Google Play Services sebagai layanan dasar '
                          'perangkat.',
                      'Brevo: mengirim email kode verifikasi saat wali lupa '
                          'kata sandi.',
                      'Layanan pembacaan IP pihak ketiga (ipify.org, ipapi.co, '
                          'api.ip.sb): memeriksa alamat IP publik saat absensi '
                          'mode Wi-Fi.',
                      'Penyedia jadwal sholat, kalender hijriah, dan audios '
                          'Al-Qur\'an (equran.id, use.apiindonesia.id, '
                          'cdn.islamic.network), serta konten dari syathiby.id, '
                          'untuk mengisi fitur doa, jadwal, dan materi di '
                          'aplikasi.',
                      'Google Play Store: statistik pemasangan dan pembaruan '
                          'yang dikumpulkan Google sebagai toko aplikasi.',
                      'Penyedia hosting dan server yang menyimpan data aplikasi '
                          '(VPS HestiaCP dan cPanel), terikat kewajiban '
                          'kerahasiaan.',
                      'Plugin WordPress di situs kami: Elementor untuk '
                          'tampilan halaman dan Complianz untuk banner '
                          'persetujuan cookie. Plugin tersebut tidak menerima '
                          'data pribadi Anda.',
                      'Pejabat berwenang atau pihak lain berdasarkan '
                          'persetujuan Anda atau kewajiban hukum.',
                    ],
                  ),
                ],
              ),
              const _Section(
                number: '5',
                title: 'Cookie',
                children: [
                  _Paragraph(
                    'Situs kami menggunakan cookie esensial (sesi login panel dan '
                    'banner persetujuan cookie) serta cookie teknis dari '
                    'penyedia jaringan untuk keamanan. Sebelum Anda '
                    'menyetujui cookie, banner memblokir cookie non-esensial. '
                    'Tidak ada cookie iklan pihak ketiga yang memprofilkan '
                    'Anda. API yang dipakai aplikasi tidak memakai cookie. '
                    'Cookie dapat Anda hapus atau atur melalui pengaturan '
                    'browser.',
                  ),
                ],
              ),
              const _Section(
                number: '6',
                title: 'Retensi dan penghapusan',
                children: [
                  _BulletList(
                    [
                      'Data akun dan data akademik disimpan selama Anda masih '
                          'terhubung dengan Ma\'had (tenaga pengajar, '
                          'karyawan, atau wali santri) dan selama periode '
                          'arsip yang diperlukan untuk keperluan administrasi '
                          'sekolah.',
                      'Data absensi, izin, dan rekap disimpan sesuai kebutuhan '
                          'administrasi dan rekap sekolah; data absensi yang '
                          'tidak lagi terhubung dihapus ke arsip, bukan '
                          'dibuang.',
                      'Berkas yang Anda unggah (foto berkas, bukti transfer, dan '
                          'sejenisnya) dihapus dari server paling lama 3 bulan '
                          'setelah diunggah, sementara catatan auditnya tetap '
                          'disimpan.',
                      'Catatan aktivitas dan log teknis dibersihkan secara '
                          'berkala (catatan aktivitas yang berhasil disimpan '
                          'sekitar 1 tahun).',
                      'Permintaan penghapusan, koreksi, atau penyalinan data '
                          'dapat diajukan melalui kontak di bagian 11. '
                          'Pengajuan diproses manual oleh pengelola Ma\'had.',
                    ],
                  ),
                ],
              ),
              const _Section(
                number: '7',
                title: 'Keamanan',
                children: [
                  _Paragraph(
                    'Seluruh layanan memakai HTTPS. Kata sandi disimpan dalam '
                    'bentuk ringkasan (hash) dan tidak ditampilkan kembali '
                    'kepada siapa pun. Akses dibatasi berdasarkan peran, '
                    'aktivitas penting tercatat pada log audit, dan data '
                    'dicadangkan secara berkala. Tidak ada metode penyimpanan '
                    'atau pengiriman yang 100% aman; bila terjadi insiden yang '
                    'berdampak pada data Anda, kami akan memberitahukan pihak '
                    'terdampak sesuai kewajiban hukum.',
                  ),
                ],
              ),
              const _Section(
                number: '8',
                title: 'Privasi anak',
                children: [
                  _Paragraph(
                    'Sebagian data yang kami proses adalah data santri (anak di '
                    'bawah 18 tahun): identitas, NIK orang tua, alamat, foto, '
                    'serta data kehadiran, hafalan, dan kesehatan. Data '
                    'tersebut dikumpulkan dalam rangka pendidikan atas nama '
                    'orang tua atau wali yang menjadi pemohon akun. Pada '
                    'pendaftaran PSB, orang tua atau wali menyatakan sebagai '
                    'penanggung jawab dan menyetujui pemrosesan data tersebut '
                    'ketika mengisi dan mengirim formulir. Kami tidak '
                    'menggunakan data anak untuk iklan, profilasi, atau '
                    'penjualan data. Orang tua atau wali dapat meminta koreksi '
                    'atau penghapusan data anak melalui kontak di bagian 11.',
                  ),
                ],
              ),
              const _Section(
                number: '9',
                title: 'Hak Anda',
                children: [
                  _Paragraph('Anda berhak:'),
                  _BulletList(
                    [
                      'melihat data yang kami simpan tentang Anda;',
                      'memperbaikinya bila tidak akurat;',
                      'meminta penghapusan data;',
                      'menarik persetujuan yang sebelumnya Anda berikan;',
                      'membatasi sebagian pemrosesan data; dan',
                      'meminta salinan data dalam format yang dapat dibaca.',
                    ],
                    ordered: true,
                  ),
                  _Paragraph(
                    'Pengajuan dikirim ke surel pada bagian 11 dan kami proses '
                    'paling lambat 30 hari kerja. Sebagian data dapat Anda '
                    'ubah sendiri melalui aplikasi.',
                  ),
                ],
              ),
              const _Section(
                number: '10',
                title: 'Perubahan kebijakan',
                children: [
                  _Paragraph(
                    'Kami dapat memperbarui kebijakan ini sesuai kebutuhan. '
                    'Tanggal berlaku dan nomor versi tertera di bagian atas '
                    'halaman ini. Perubahan penting kami memberitahukan melalui '
                    'aplikasi atau situs. Versi sebelumnya dapat diminta kepada '
                    'kami.',
                  ),
                ],
              ),
              const _Section(
                number: '11',
                title: 'Kontak',
                children: [
                  _BulletList(
                    [
                      'Surel: syathibyofficial@gmail.com',
                      'Telepon atau WhatsApp: 08598601575',
                      'Situs: syathiby.id/kontak',
                      'Alamat: Kp. Tengah, Cileungsi, Kabupaten Bogor, Jawa '
                          'Barat 16820, Indonesia',
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Dengan menggunakan Aplikasi $_appName, '
                        'anda menyetujui Kebijakan Privasi ini.',
                        style: TextStyle(
                          fontSize: 13,
                          color: colorScheme.onSurface,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.appName,
    required this.lastUpdated,
    required this.developer,
  });

  final String appName;
  final String lastUpdated;
  final String developer;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primaryContainer,
            colorScheme.primaryContainer.withOpacity(0.5),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.shield_outlined,
                  color: colorScheme.onPrimary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Kebijakan Privasi',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            appName,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            developer,
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onPrimaryContainer.withOpacity(0.85),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.update,
                size: 14,
                color: colorScheme.onPrimaryContainer.withOpacity(0.7),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Berlaku sejak: $lastUpdated',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onPrimaryContainer.withOpacity(0.7),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.number,
    required this.title,
    required this.children,
  });

  final String number;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  number,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          height: 1.55,
          color: colorScheme.onSurface.withOpacity(0.85),
        ),
      ),
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList(
    this.items, {
    this.ordered = false,
    this.indent = 0,
  });

  final List<String> items;
  final bool ordered;
  final int indent;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(left: indent.toDouble(), bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (ordered)
                    Padding(
                      padding: const EdgeInsets.only(top: 1, right: 6),
                      child: SizedBox(
                        width: 18,
                        child: Text(
                          '${i + 1}.',
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.5,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(top: 6, right: 8),
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  Expanded(
                    child: Text(
                      items[i],
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: colorScheme.onSurface.withOpacity(0.85),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
