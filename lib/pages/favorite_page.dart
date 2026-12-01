import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/favorite_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/studytrip_app_bar.dart';
import 'university_detail_page.dart';

// Daftar kampus favorit. Seluruh isinya reaktif lewat Obx().
class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = FavoriteController.to;
    return Scaffold(
      backgroundColor: ToolColors.cream,
      appBar: const StudyTripAppBar(title: 'Kampus Favorit'),
      body: Obx(() {
        final items = c.favorites;
        if (items.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'Belum ada kampus favorit.\nBuka detail kampus lalu ketuk ikon hati.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (_, i) {
            final u = items[i];
            return Card(
              child: ListTile(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => UniversityDetailPage(university: u),
                  ),
                ),
                leading: SizedBox(
                  width: 52,
                  height: 52,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: u.asset == null
                        ? Icon(u.icon)
                        : Image.asset(
                            u.asset!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Icon(u.icon),
                          ),
                  ),
                ),
                title: Text(u.name),
                subtitle: Text(u.place),
                trailing: IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => c.remove(u.name),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
