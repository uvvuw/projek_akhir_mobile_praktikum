import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/current_user.dart';
import '../data/universities.dart';

// Penyimpanan: SharedPreferences
// State reaktif: GetX 
// Otomatis memuat ulang data jika akun yang login berganti.
class FavoriteController extends GetxController {
  static const _prefix = 'favorites_';

  // Aman dipanggil kapan pun: kalau belum/tidak lagi terdaftar, dibuat ulang.
  static FavoriteController get to => Get.isRegistered<FavoriteController>()
      ? Get.find<FavoriteController>()
      : Get.put(FavoriteController(), permanent: true);

  final RxList<String> _names = <String>[].obs;
  String? _loadedKey;
  Future<void>? _loading;

  String get _owner => CurrentUser.id ?? 'guest';
  String get _key => '$_prefix$_owner';

  // Muat data jika pemilik data (akun) berbeda dari yang sudah dimuat.
  // _load() baru mengubah Rx setelah await pertama, jadi aman dipanggil
  // dari getter yang dipakai saat widget sedang build.
  void _sync() {
    if (_loadedKey == _owner) return;
    _loadedKey = _owner;
    _loading = _load(_owner);
  }

  // READ: ambil semua favorit milik akun ini dari SharedPreferences.
  Future<void> _load(String owner) async {
    List<String> saved = const [];
    try {
      final prefs = await SharedPreferences.getInstance();
      saved = prefs.getStringList('$_prefix$owner') ?? const [];
    } catch (_) {
      // gagal baca -> anggap belum ada favorit, aplikasi tetap jalan
    }
    if (owner != _owner) return; // akun sudah berganti saat menunggu
    _names.assignAll(saved);
  }

  // Simpan seluruh daftar favorit akun ini ke SharedPreferences.
  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, _names.toList());
    } catch (_) {
      // gagal simpan -> favorit hanya bertahan di memori sesi ini
    }
  }

  int get count {
    _sync();
    return _names.length;
  }

  List<University> get favorites {
    _sync();
    return kUniversities.where((u) => _names.contains(u.name)).toList();
  }

  bool isFavorite(String name) {
    _sync();
    return _names.contains(name);
  }

  @override
  void onInit() {
    super.onInit();
    _sync();
  }

  // CREATE / DELETE: tambah jika belum ada, hapus jika sudah ada.
  Future<void> toggle(University u) async {
    _sync();
    await _loading; // pastikan data lama sudah termuat sebelum diubah
    if (_names.contains(u.name)) {
      _names.remove(u.name);
    } else {
      _names.add(u.name);
    }
    await _save();
  }

  // DELETE
  Future<void> remove(String name) async {
    _sync();
    await _loading;
    _names.remove(name);
    await _save();
  }

  // Dipanggil saat logout: kosongkan memori (data di SharedPreferences
  // tetap ada, dimuat lagi saat akun yang sama login).
  void clear() {
    _names.clear();
    _loadedKey = null;
    _loading = null;
  }
}