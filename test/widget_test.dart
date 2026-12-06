import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pawcare/main.dart';
import 'package:pawcare/services/animal_service.dart';
import 'package:pawcare/services/veterinarian_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('PawCare affiche les écrans principaux et la navigation', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final service = AnimalService();
    final veterinarianService = VeterinarianService();
    await tester.pumpWidget(
      PawCareApp(
        animalService: service,
        veterinarianService: veterinarianService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PawCare'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Animaux recommandés'),
      320,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Animaux recommandés'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explorer les animaux'), findsOneWidget);

    await tester.tap(find.text('Vétos'));
    await tester.pumpAndSettle();
    expect(find.text('Vétérinaires'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Dr. Camille Moreau'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Dr. Camille Moreau'));
    await tester.pumpAndSettle();
    expect(find.text('Coordonnées'), findsOneWidget);

    await tester.tap(find.byTooltip('Choisir un rendez-vous'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nom de l’animal'),
      'Milo',
    );
    final timeField = find.byType(DropdownButtonFormField<String>).last;
    await tester.ensureVisible(timeField);
    await tester.pumpAndSettle();
    await tester.tap(timeField);
    await tester.pumpAndSettle();
    await tester.tap(find.text('09:00').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Enregistrer la demande'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer la demande'));
    await tester.pumpAndSettle();
    expect(veterinarianService.appointments, hasLength(1));
    expect(veterinarianService.appointments.single.petName, 'Milo');
    expect(veterinarianService.upcomingAppointments, hasLength(1));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lost & Found'));
    await tester.pumpAndSettle();
    expect(find.text('Perdus & Trouvés'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Mon Profil'), findsOneWidget);
  });
}
