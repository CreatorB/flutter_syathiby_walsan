import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:rabbaanii_portal/di/providers.dart';
import 'package:rabbaanii_portal/presentation/settings/setting/change_password_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpLayarUbahPassword(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();

    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MaterialApp(
          home: ChangePasswordScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  Future<bool> validasiForm(WidgetTester tester) async {
    final formState = tester.state<FormState>(find.byType(Form));
    final sah = formState.validate();
    await tester.pump();
    return sah;
  }

  testWidgets('sandi satu karakter lolos validasi', (tester) async {
    await pumpLayarUbahPassword(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password lama'),
      'lama',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password baru'),
      'a',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Konfirmasi Password'),
      'a',
    );

    expect(await validasiForm(tester), isTrue);
    expect(find.text('Password baru minimal 6 karakter'), findsNothing);
  });

  testWidgets('sandi kosong ditolak', (tester) async {
    await pumpLayarUbahPassword(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password lama'),
      'lama',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password baru'),
      '',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Konfirmasi Password'),
      '',
    );

    expect(await validasiForm(tester), isFalse);
    expect(find.text('Password baru wajib diisi'), findsOneWidget);
  });

  testWidgets('konfirmasi berbeda dari sandi baru ditolak', (tester) async {
    await pumpLayarUbahPassword(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password lama'),
      'lama',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password baru'),
      'abc',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Konfirmasi Password'),
      'abd',
    );

    expect(await validasiForm(tester), isFalse);
    expect(
      find.text('Konfirmasi password tidak sama dengan password baru'),
      findsOneWidget,
    );
  });
}
