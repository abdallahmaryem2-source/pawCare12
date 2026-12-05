import 'package:flutter_test/flutter_test.dart';
import 'package:pawcare/main.dart';
import 'package:pawcare/services/animal_service.dart';

void main() {
  testWidgets('PawCare affiche les écrans principaux et la navigation', (
    WidgetTester tester,
  ) async {
    final service = AnimalService();
    await tester.pumpWidget(PawCareApp(animalService: service));
    await tester.pumpAndSettle();

    expect(find.text('PawCare'), findsWidgets);
    expect(find.text('Animaux recommandés'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explorer les animaux'), findsOneWidget);

    await tester.tap(find.text('Lost & Found'));
    await tester.pumpAndSettle();
    expect(find.text('Perdus & Trouvés'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Mon Profil'), findsOneWidget);
  });
}
