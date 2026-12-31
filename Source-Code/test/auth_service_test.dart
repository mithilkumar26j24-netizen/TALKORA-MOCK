import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkora/models/auth_user.dart';
import 'package:talkora/services/auth_service.dart';

void main() {
  late AuthService authService;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    authService = AuthService();
  });

  group('AuthService', () {
    test('signs up, prevents duplicate emails, and signs in', () async {
      final created = await authService.signUp(
        name: 'Aarav Mehta',
        email: 'aarav@talkora.app',
        password: 'password123',
      );
      expect(created.success, isTrue);
      expect(created.user?.name, 'Aarav Mehta');

      final duplicate = await authService.signUp(
        name: 'Aarav Duplicate',
        email: 'aarav@talkora.app',
        password: 'password456',
      );
      expect(duplicate.success, isFalse);

      await authService.signOut();
      expect(await authService.loadSession(), isNull);

      final wrongPass = await authService.signIn(
        email: 'aarav@talkora.app',
        password: 'wrong',
      );
      expect(wrongPass.success, isFalse);

      final loginOk = await authService.signIn(
        email: 'aarav@talkora.app',
        password: 'password123',
      );
      expect(loginOk.success, isTrue);
      expect(loginOk.user?.provider, AuthProviderType.email);
    });

    test('resets password for an existing account', () async {
      await authService.signUp(
        name: 'Maya Patel',
        email: 'maya@talkora.app',
        password: 'oldPassword1',
      );
      await authService.signOut();

      final reset = await authService.resetPassword(
        email: 'maya@talkora.app',
        newPassword: 'newPassword2',
      );
      expect(reset.success, isTrue);

      final oldAttempt = await authService.signIn(
        email: 'maya@talkora.app',
        password: 'oldPassword1',
      );
      expect(oldAttempt.success, isFalse);

      final newAttempt = await authService.signIn(
        email: 'maya@talkora.app',
        password: 'newPassword2',
      );
      expect(newAttempt.success, isTrue);
    });

    test('supports Google sign-in session', () async {
      final result = await authService.signInWithGoogle(
        name: 'Maya Patel',
        email: 'maya.patel@gmail.com',
      );
      expect(result.success, isTrue);
      expect(result.user?.provider, AuthProviderType.google);
    });
  });
}
