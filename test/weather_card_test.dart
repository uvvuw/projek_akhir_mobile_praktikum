import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studytrip/data/universities.dart';
import 'package:studytrip/data/weather_repository.dart';
import 'package:studytrip/widgets/weather_card.dart';

class _FakeWeatherRepository extends WeatherRepository {
  _FakeWeatherRepository(this.result);

  final WeatherData result;
  String? requestedUniversity;

  @override
  Future<WeatherData> getWeatherForUniversity(University university) async {
    requestedUniversity = university.name;
    return result;
  }

  @override
  void close() {}
}

void main() {
  testWidgets('menampilkan cuaca kampus tujuan dari repository', (
    tester,
  ) async {
    final repository = _FakeWeatherRepository(
      WeatherData(
        temperature: 12.4,
        condition: 'Cerah',
        clothingTip: 'Mantel tipis disarankan',
        weatherCode: 0,
        relativeHumidity: 72,
        windSpeed: 8,
        fetchedAt: DateTime(2026, 10, 28),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WeatherCard(
            destinationUniversity: kUniversities.first,
            repository: repository,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.requestedUniversity, 'The University of Edinburgh');
    expect(find.text('12°C'), findsOneWidget);
    expect(find.text('Cerah'), findsOneWidget);
    expect(find.text('Kelembapan 72%'), findsOneWidget);
    expect(find.text('Mantel tipis disarankan'), findsOneWidget);
  });

  testWidgets('meminta pengguna memilih kampus tujuan', (tester) async {
    final repository = _FakeWeatherRepository(
      WeatherData(
        temperature: 12,
        condition: 'Cerah',
        clothingTip: 'Pakaian nyaman',
        weatherCode: 0,
        relativeHumidity: 72,
        windSpeed: 8,
        fetchedAt: DateTime(2026, 10, 28),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: WeatherCard(repository: repository)),
      ),
    );

    expect(repository.requestedUniversity, isNull);
    expect(
      find.text('Pilih kampus untuk melihat cuaca dan saran pakaian.'),
      findsOneWidget,
    );
  });

  testWidgets('memperbarui cuaca saat kampus tujuan berubah', (tester) async {
    final repository = _FakeWeatherRepository(
      WeatherData(
        temperature: 12,
        condition: 'Cerah',
        clothingTip: 'Pakaian nyaman',
        weatherCode: 0,
        relativeHumidity: 72,
        windSpeed: 8,
        fetchedAt: DateTime(2026, 10, 28),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WeatherCard(
            destinationUniversity: kUniversities.first,
            repository: repository,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WeatherCard(
            destinationUniversity: kUniversities[1],
            repository: repository,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.requestedUniversity, kUniversities[1].name);
  });
}
