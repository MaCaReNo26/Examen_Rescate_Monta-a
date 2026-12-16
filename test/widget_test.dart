import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rescate_montana/logic/fall_detector_engine.dart';
import 'package:rescate_montana/models/rescue_models.dart';
import 'package:rescate_montana/providers/rescue_controller.dart';
import 'package:rescate_montana/screens/role_selection_screen.dart';

void main() {
  test('Motor de caídas: reposo (9.8 m/s²) y sacudida leve no disparan caída', () {
    final engine = FallDetectorEngine();
    expect(engine.processAcceleration(9.8), isFalse);
    expect(engine.processAcceleration(14.5), isFalse);
  });

  test('Motor de caídas: caída libre (< 3.5 m/s²) seguida de impacto (> 22 m/s²) dispara caída', () {
    final engine = FallDetectorEngine();
    expect(engine.processAcceleration(2.1), isFalse);
    expect(engine.processAcceleration(25.4), isTrue);
  });

  testWidgets('Pantalla de inicio muestra roles con emojis y alterna modo claro/oscuro',
      (WidgetTester tester) async {
    final controller = RescueController();

    await tester.pumpWidget(
      AnimatedBuilder(
        animation: controller,
        builder: (context, _) => MaterialApp(
          themeMode: controller.themeMode,
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          home: RoleSelectionScreen(controller: controller),
        ),
      ),
    );

    expect(find.text('🧗 Entrar como andinista'), findsOneWidget);
    expect(find.text('🚑 Entrar como rescatista'), findsOneWidget);
    expect(controller.themeMode, ThemeMode.light);

    await tester.tap(find.byIcon(Icons.dark_mode));
    await tester.pump();
    expect(controller.themeMode, ThemeMode.dark);
  });

  test('Salida segura del andinista exige espera de 30 segundos antes de confirmar', () {
    final controller = RescueController();
    controller.currentRole = UserRole.climber;

    controller.onExitButtonPressed();
    expect(controller.isExitWaiting, isTrue);
    expect(controller.exitWaitRemaining, 30);
    expect(controller.canConfirmExit, isFalse);
    expect(controller.currentRole, UserRole.climber);
  });

  test('Simulación de caída inicia cuenta regresiva de 20 segundos', () {
    final controller = RescueController();
    controller.currentRole = UserRole.climber;

    controller.triggerPossibleFall(simulated: true);
    expect(controller.isFallCountdownActive, isTrue);
    expect(controller.fallSecondsRemaining, 20);
    expect(controller.isSimulatedAccel, isTrue);
  });
}