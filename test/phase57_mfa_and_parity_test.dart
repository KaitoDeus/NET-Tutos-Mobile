import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:net_tutos_mobile/core/models/models.dart';
import 'package:net_tutos_mobile/core/providers.dart';
import 'package:net_tutos_mobile/core/services/api_client.dart';
import 'package:net_tutos_mobile/core/theme/app_theme.dart';
import 'package:net_tutos_mobile/features/activity/activity_screen.dart';
import 'package:net_tutos_mobile/features/arena/arena_screen.dart';
import 'package:net_tutos_mobile/features/auth/login_screen.dart';
import 'package:net_tutos_mobile/features/projects/projects_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AuthResult and verifyTwoFactor support TOTP challenge flow', () async {
    final challenge = AuthResult.fromJson({
      'isSuccess': false,
      'requiresTwoFactor': true,
      'twoFactorToken': 'challenge-123',
      'message': 'Code required',
    });
    expect(challenge.requiresTwoFactor, isTrue);
    expect(challenge.twoFactorToken, 'challenge-123');
    expect(challenge.token, isNull);

    final mockClient = MockClient((req) async {
      if (req.url.path.endsWith('/auth/verify-2fa')) {
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        expect(body['twoFactorToken'], 'challenge-123');
        expect(body['code'], '123456');
        return http.Response(
          jsonEncode({
            'isSuccess': true,
            'message': 'OK',
            'token': 'real-jwt-token',
            'user': {'id': 'u1', 'username': 'dev', 'email': 'dev@test.local', 'fullName': 'Dev'},
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final tmp = await Directory.systemTemp.createTemp('mfa_test_');
    addTearDown(() async => tmp.delete(recursive: true));
    final api = NetTutosApiClient(
      httpClient: mockClient,
      storageDirectory: tmp,
      initialBaseUrl: 'http://localhost:5000/api/mobile',
      initialLanguage: 'en',
    );

    final verified = await api.verifyTwoFactor(twoFactorToken: 'challenge-123', code: '123456');
    expect(verified.isSuccess, isTrue);
    expect(verified.token, 'real-jwt-token');
    expect(api.isAuthenticated, isTrue);
  });

  testWidgets('LoginScreen transitions to 2FA step and toggles recovery code mode', (tester) async {
    SharedPreferences.setMockInitialValues({'net_tutos_mobile_lang': 'en'});
    final prefs = await SharedPreferences.getInstance();
    final tmp = (await tester.runAsync(() => Directory.systemTemp.createTemp('mfa_ui_')))!;
    addTearDown(() async {
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    });

    final mockClient = MockClient((req) async {
      if (req.url.path.endsWith('/auth/login')) {
        return http.Response(
          jsonEncode({
            'isSuccess': false,
            'requiresTwoFactor': true,
            'twoFactorToken': 'tmp-challenge',
            'message': 'Enter 6-digit code',
          }),
          200,
        );
      }
      return http.Response('[]', 200);
    });

    final api = NetTutosApiClient(
      httpClient: mockClient,
      storageDirectory: tmp,
      initialBaseUrl: 'http://localhost:5000/api/mobile',
      initialLanguage: 'en',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          apiClientProvider.overrideWithValue(api),
        ],
        child: MaterialApp(theme: AppTheme.light(), home: const LoginScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'mfa@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'Password123!');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Two-Factor Verification'), findsOneWidget);
    await tester.tap(find.text('Use a recovery code'));
    await tester.pumpAndSettle();
    expect(find.text('Recovery Code'), findsOneWidget);
  });

  testWidgets('ArenaScreen, ProjectsScreen, and ActivityScreen render API payloads cleanly', (tester) async {
    SharedPreferences.setMockInitialValues({'net_tutos_mobile_lang': 'en'});
    final prefs = await SharedPreferences.getInstance();
    final tmp = (await tester.runAsync(() => Directory.systemTemp.createTemp('parity_ui_')))!;
    addTearDown(() async {
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    });

    final mockClient = MockClient((req) async {
      final path = req.url.path;
      if (path.endsWith('/api/arena/rooms')) {
        return http.Response(
          jsonEncode([
            {'roomCode': 'ARENA-01', 'titleEn': 'LINQ Duel', 'difficulty': 'Middle', 'status': 'Waiting', 'playerCount': 1}
          ]),
          200,
        );
      }
      if (path.endsWith('/api/arena/leaderboard')) {
        return http.Response(
          jsonEncode([
            {'playerName': 'Alex', 'eloRating': 1320, 'wins': 5, 'losses': 1}
          ]),
          200,
        );
      }
      if (path.endsWith('/api/projects')) {
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'title': 'Enterprise E-Shop API',
              'slug': 'eshop-api',
              'shortDescription': 'Clean Architecture Web API',
              'techStack': '.NET 10, Postgres',
              'level': 'Advanced',
              'estimatedHours': 20,
              'rewardXp': 200,
              'totalSubmissions': 3
            }
          ]),
          200,
        );
      }
      if (path.endsWith('/api/activity')) {
        return http.Response(
          jsonEncode([
            {'id': 1, 'userDisplayName': 'Alex', 'title': 'Solved Two Sum', 'timeAgo': '2m ago', 'xpEarned': 30}
          ]),
          200,
        );
      }
      return http.Response('[]', 200);
    });

    final api = NetTutosApiClient(
      httpClient: mockClient,
      storageDirectory: tmp,
      initialBaseUrl: 'http://localhost:5000/api/mobile',
      initialLanguage: 'en',
    );

    Widget wrap(Widget child) => ProviderScope(
          overrides: [
            sharedPrefsProvider.overrideWithValue(prefs),
            apiClientProvider.overrideWithValue(api),
          ],
          child: MaterialApp(theme: AppTheme.light(), home: child),
        );

    await tester.pumpWidget(wrap(const ArenaScreen()));
    await tester.pumpAndSettle();
    expect(find.text('LINQ Duel'), findsOneWidget);
    expect(find.text('1320 ELO'), findsOneWidget);

    await tester.pumpWidget(wrap(const ProjectsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Enterprise E-Shop API'), findsOneWidget);

    await tester.pumpWidget(wrap(const ActivityScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Solved Two Sum'), findsOneWidget);
  });
}
