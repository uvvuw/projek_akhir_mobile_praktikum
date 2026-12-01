import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/current_user.dart';
import '../data/universities.dart';
import '../models/favorite_university.dart';

// Penyimpanan: Hive - box 'favorites', satu entri per kampus per akun.
// State reaktif: GetX (Modul 8, bonus) - [RxList] + Obx().
// Otomatis memuat ulang data jika akun yang login berganti.
class FavoriteController extends GetxController {
  static const boxName = 'favorites';

  // Aman dipanggil kapan pun: kalau belum/tidak lagi terdaftar, dibuat ulang.
  static FavoriteController get to => Get.isRegistered<FavoriteController>()
      ? Get.find<FavoriteController>()
      : Get.put(FavoriteController(), permanent: true);

  final RxList<String> _names = <String>[].obs;
  String? _loadedKey;

  String get _owner => CurrentUser.id ?? 'guest';

  Box<FavoriteUniversity>? get _box =>
      Hive.isBoxOpen(boxName) ? Hive.box<FavoriteUniversity>(boxName) : null;

  // Muat data jika pemilik data (akun) berbeda dari yang sudah dimuat.
  // Dijalankan di microtask agar tidak mengubah Rx saat widget sedang build.
  void _sync() {
    if (_loadedKey == _owner) return;
    _loadedKey = _owner;
    Future.microtask(_load);
  }

  // READ: ambil semua favorit milik akun ini dari Hive.
  void _load() {
    final box = _box;
    if (box == null) {
      _names.clear();
      return;
    }
    _names.assignAll(
      box.values.where((f) => f.ownerId == _owner).map((f) => f.name),
    );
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

  FavoriteUniversity? _find(Box<FavoriteUniversity> box, String name) {
    for (final f in box.values) {
      if (f.ownerId == _owner && f.name == name) return f;
    }
    return null;
  }

  // CREATE / DELETE: tambah jika belum ada, hapus jika sudah ada.
  Future<void> toggle(University u) async {
    _sync();
    final box = _box;
    if (box == null) return;
    final existing = _find(box, u.name);
    if (existing != null) {
      _names.remove(u.name);
      await existing.delete();
    } else {
      _names.add(u.name);
      await box.add(
        FavoriteUniversity(
          ownerId: _owner,
          name: u.name,
          addedAt: DateTime.now(),
        ),
      );
    }
  }

  // DELETE
  Future<void> remove(String name) async {
    final box = _box;
    _names.remove(name);
    if (box == null) return;
    await _find(box, name)?.delete();
  }

  // Dipanggil saat logout: kosongkan memori (data di Hive tetap ada,
  // dimuat lagi saat akun yang sama login).
  void clear() {
    _names.clear();
    _loadedKey = null;
  }
}
