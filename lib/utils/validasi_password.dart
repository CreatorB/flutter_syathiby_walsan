import 'package:form_builder_validators/form_builder_validators.dart';

String? validasiPasswordWajibIsi(String? nilai, {String? pesan}) {
  return FormBuilderValidators.required<String>(errorText: pesan).call(nilai);
}

String? validasiKonfirmasiPassword(
  String? nilai,
  String passwordBaru, {
  String pesanKosong = 'Konfirmasi password wajib diisi',
  String pesanTidakSama = 'Konfirmasi password tidak sama dengan password baru',
}) {
  if (nilai == null || nilai.isEmpty) {
    return pesanKosong;
  }
  if (nilai != passwordBaru) {
    return pesanTidakSama;
  }
  return null;
}
