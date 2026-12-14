import 'package:flutter_test/flutter_test.dart';
import 'package:smart_campus/main.dart';
import 'package:smart_campus/services/settings_service.dart';

void main() {
  testWidgets('Smart Campus app starts', (WidgetTester tester) async {
    await tester.pumpWidget(
      SmartCampusApp(
        initialDarkMode: false,
        settingsService: SettingsService(),
      ),
    );

    expect(find.text('Smart Campus'), findsOneWidget);
  });
}
