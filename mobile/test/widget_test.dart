import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:colorvista/main.dart';
import 'package:colorvista/providers/app_state.dart';

void main() {
  testWidgets('ColorVistaApp splash screen load test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppState()),
        ],
        child: const ColorVistaApp(),
      ),
    );

    // Verify that the splash screen elements exist
    expect(find.text('ColorVista AI'), findsOneWidget);
    expect(find.text('Smart Paint & Wallpaper Visualizer'), findsOneWidget);
  });
}
