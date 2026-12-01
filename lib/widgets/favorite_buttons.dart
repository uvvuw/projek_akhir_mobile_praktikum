import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/favorite_controller.dart';
import '../data/universities.dart';
import '../pages/favorite_page.dart';
import '../theme/app_theme.dart';

// Ikon hati di AppBar Eksplorasi + badge jumlah favorit (Obx).
class FavoriteBadgeButton extends StatelessWidget {
  const FavoriteBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = FavoriteController.to;
    return IconButton(
      tooltip: 'Kampus favorit',
      onPressed: () =>
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const FavoritePage())),
      icon: Obx(
        () => Badge(
          isLabelVisible: c.count > 0,
          label: Text('${c.count}'),
          child: const Icon(Icons.favorite_border, color: kSecondary),
        ),
      ),
    );
  }
}

// Tombol hati di halaman Detail Kampus: tambah / hapus dari favorit.
class FavoriteToggleButton extends StatelessWidget {
  const FavoriteToggleButton({super.key, required this.university});

  final University university;

  @override
  Widget build(BuildContext context) {
    final c = FavoriteController.to;
    return Obx(() {
      final fav = c.isFavorite(university.name);
      return IconButton(
        tooltip: fav ? 'Hapus dari favorit' : 'Tambah ke favorit',
        onPressed: () {
          c.toggle(university);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                duration: const Duration(seconds: 2),
                content: Text(
                  fav
                      ? '${university.name} dihapus dari favorit'
                      : '${university.name} ditambahkan ke favorit',
                ),
              ),
            );
        },
        icon: Icon(
          fav ? Icons.favorite : Icons.favorite_border,
          color: fav ? Colors.redAccent : kSecondary,
        ),
      );
    });
  }
}
