import 'package:flutter_test/flutter_test.dart';
import 'package:stvt_user_management/models/user.dart';
import 'package:stvt_user_management/providers/user_provider.dart';

void main() {
  group('UserProvider tests', () {
    late UserProvider userProvider;

    setUp(() {
      userProvider = UserProvider();
    });

    test('Initial properties should be empty/default', () {
      expect(userProvider.users, isEmpty);
      expect(userProvider.isLoading, isFalse);
      expect(userProvider.errorMessage, isNull);
      expect(userProvider.searchQuery, isEmpty);
    });

    test('loadUsers fetches mocked users list', () async {
      final Future<void> loadFuture = userProvider.loadUsers();
      
      // Should set loading to true while running
      expect(userProvider.isLoading, isTrue);
      
      await loadFuture;
      
      expect(userProvider.isLoading, isFalse);
      expect(userProvider.users, isNotEmpty);
      expect(userProvider.users.length, equals(5));
      expect(userProvider.errorMessage, isNull);
    });

    test('setSearchQuery filters user list', () async {
      await userProvider.loadUsers();
      final totalBefore = userProvider.users.length;
      
      userProvider.setSearchQuery('Nguyen');
      expect(userProvider.users.length, equals(1));
      expect(userProvider.users.first.name, contains('Nguyen'));

      userProvider.setSearchQuery('manager');
      // Case insensitive check
      expect(userProvider.users.every((u) => u.role.toLowerCase() == 'manager'), isTrue);

      userProvider.setSearchQuery('');
      expect(userProvider.users.length, equals(totalBefore));
    });

    test('addUser creates and appends user to list', () async {
      await userProvider.loadUsers();
      final originalLength = userProvider.users.length;

      final testUser = User(
        id: '99',
        name: 'Test New User',
        email: 'newuser@example.com',
        role: 'User',
        isActive: true,
      );

      final success = await userProvider.addUser(testUser);
      expect(success, isTrue);
      expect(userProvider.users.length, equals(originalLength + 1));
      expect(userProvider.users.any((u) => u.id == '99'), isTrue);
    });

    test('updateUser modifies existing user details', () async {
      await userProvider.loadUsers();
      final firstUser = userProvider.users.first;
      final updatedName = 'Updated Name First';

      final userToUpdate = firstUser.copyWith(name: updatedName);
      final success = await userProvider.updateUser(userToUpdate);
      
      expect(success, isTrue);
      expect(userProvider.users.first.name, equals(updatedName));
    });

    test('deleteUser removes user from list', () async {
      await userProvider.loadUsers();
      final targetUser = userProvider.users.first;
      final originalLength = userProvider.users.length;

      final success = await userProvider.deleteUser(targetUser.id);
      expect(success, isTrue);
      expect(userProvider.users.length, equals(originalLength - 1));
      expect(userProvider.users.any((u) => u.id == targetUser.id), isFalse);
    });
  });
}
