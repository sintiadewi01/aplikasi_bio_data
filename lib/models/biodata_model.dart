import 'dart:typed_data';

class Biodata {
  String? nama;
  String? nim;
  String? prodi;
  String? universitas;
  String? semester;
  String? alamat;
  String? email;
  String? noHp;
  List<String> hobi;
  String? motto;
  String? fotoPath;
  String? fotoUrl;  // Untuk web support
  Uint8List? fotoBytes; // Untuk simpan gambar sebagai bytes

  Biodata({
    this.nama,
    this.nim,
    this.prodi,
    this.universitas,
    this.semester,
    this.alamat,
    this.email,
    this.noHp,
    this.hobi = const [],
    this.motto,
    this.fotoPath,
    this.fotoUrl,
    this.fotoBytes,
  });

  // Convert to Map untuk disimpan di SharedPreferences
  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'nim': nim,
      'prodi': prodi,
      'universitas': universitas,
      'semester': semester,
      'alamat': alamat,
      'email': email,
      'noHp': noHp,
      'hobi': hobi.join('|'),
      'motto': motto,
      'fotoPath': fotoPath,
      'fotoUrl': fotoUrl,
    };
  }

  // Create from Map
  static Biodata fromMap(Map<String, dynamic> map) {
    return Biodata(
      nama: map['nama'],
      nim: map['nim'],
      prodi: map['prodi'],
      universitas: map['universitas'],
      semester: map['semester'],
      alamat: map['alamat'],
      email: map['email'],
      noHp: map['noHp'],
      hobi: (map['hobi'] as String).split('|'),
      motto: map['motto'],
      fotoPath: map['fotoPath'],
      fotoUrl: map['fotoUrl'],
    );
  }
}