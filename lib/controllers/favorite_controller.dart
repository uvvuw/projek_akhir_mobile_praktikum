import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/current_user.dart';
import '../data/universities.dart';

// State reaktif: [RxList] -> UI yang dibungkus Obx() update otomatis.
// Disimpan di SharedPreferences per akun.
// Otomatis memuat ulang data jika akun yang login berganti.
class FavoriteController extends GetxController {
  // Aman dipanggil kapan pun: kalau belum/tidak lagi terdaftar, dibuat ulang.
  static FavoriteController get to => Get.isRegistered<FavoriteController>()
      ? Get.find<FavoriteController>()
      : Get.put(FavoriteController(), permanent: true);

  final RxList<String> _names = <String>[].obs;
  String? _loadedKey;

  String get _key => 'fav_universities_${CurrentUser.id ?? 'guest'}';

  // Muat data jika pemilik data (akun) berbeda dari yang sudah dimuat.
  void _sync() {
    if (_loadedKey == _key) return;
    _loadedKey = _key;
    _load();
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

  Future<void> _load() async {
    final key = _key;
    try {
      final p = await SharedPreferences.getInstance();
      if (key != _key) return; // akun berganti saat membaca
      _names.assignAll(p.getStringList(key) ?? const []);
    } catch (_) {
      // gagal baca penyimpanan -> biarkan kosong
    }
  }

  Future<void> _save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setStringList(_key, _names.toList());
    } catch (_) {}
  }

  // Tambah jika belum ada, hapus jika sudah ada.
  void toggle(University u) {
    _sync();
    if (_names.contains(u.name)) {
      _names.remove(u.name);
    } else {
      _names.add(u.name);
    }
    _save();
  }

  void remove(String name) {
    _names.remove(name);
    _save();
  }

  // Dipanggil saat logout: kosongkan memori (data di penyimpanan tetap ada).
  void clear() {
    _names.clear();
    _loadedKey = null;
  }
}
