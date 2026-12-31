import 'package:flutter_test/flutter_test.dart';
import 'package:minuteva/features/auth/models/app_user.dart';

void main() {
  group('AppUser model', () {
    test('identifies Secretary vs Member permissions correctly', () {
      const secretary = AppUser(
        uid: 'u1',
        name: 'Ananya',
        email: 'ananya@example.com',
        communityName: 'Oakwood',
        role: UserRole.secretary,
      );
      const member = AppUser(
        uid: 'u2',
        name: 'David',
        email: 'david@example.com',
        communityName: 'Oakwood',
        role: UserRole.member,
      );

      expect(secretary.isSecretary, isTrue);
      expect(member.isSecretary, isFalse);
      expect(secretary.role.displayName, 'Secretary');
      expect(member.role.displayName, 'Member');
    });

    test('round-trips through JSON cleanly', () {
      const user = AppUser(
        uid: 'u1',
        name: 'Ananya',
        email: 'ananya@example.com',
        communityName: 'Oakwood',
        role: UserRole.secretary,
      );
      final restored = AppUser.fromJson(user.toJson());

      expect(restored.uid, user.uid);
      expect(restored.name, user.name);
      expect(restored.email, user.email);
      expect(restored.communityName, user.communityName);
      expect(restored.role, user.role);
    });
  });
}
