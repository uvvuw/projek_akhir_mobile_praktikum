import 'package:hive/hive.dart';

// Model Hive: satu kampus favorit milik satu akun.
// Extends [HiveObject] supaya bisa langsung di-delete()/save().
class FavoriteUniversity extends HiveObject {
  final String ownerId; // id akun pemilik (atau 'guest')
  final String name; // nama kampus (sama dengan University.name)
  final DateTime addedAt;

  FavoriteUniversity({
    required this.ownerId,
    required this.name,
    required this.addedAt,
  });
}

class FavoriteUniversityAdapter extends TypeAdapter<FavoriteUniversity> {
  @override
  final int typeId = 0;

  @override
  FavoriteUniversity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FavoriteUniversity(
      ownerId: fields[0] as String,
      name: fields[1] as String,
      addedAt: fields[2] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, FavoriteUniversity obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.ownerId)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.addedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FavoriteUniversityAdapter && typeId == other.typeId;
}
