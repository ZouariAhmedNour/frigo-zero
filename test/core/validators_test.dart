import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('refuse un email vide', () {
      expect(Validators.email(''), isNotNull);
    });
    test('refuse un format invalide', () {
      expect(Validators.email('ahmed@'), isNotNull);
      expect(Validators.email('ahmed.exemple.com'), isNotNull);
    });
    test('accepte un email valide', () {
      expect(Validators.email('ahmed@exemple.com'), isNull);
    });
  });

  group('Validators.password', () {
    test('refuse un mot de passe trop court', () {
      expect(Validators.password('ab1'), contains('trop court'));
    });
    test('exige au moins une lettre et un chiffre', () {
      expect(Validators.password('abcdefgh'), isNotNull);
      expect(Validators.password('12345678'), isNotNull);
    });
    test('accepte un mot de passe valide', () {
      expect(Validators.password('frigo2026'), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    final validator = Validators.confirmPassword(() => 'frigo2026');

    test('refuse si les mots de passe diffèrent', () {
      expect(validator('autre1234'), isNotNull);
    });
    test('accepte si identiques', () {
      expect(validator('frigo2026'), isNull);
    });
  });

  group('Validators.displayName', () {
    test('refuse un nom trop court', () {
      expect(Validators.displayName('A'), isNotNull);
    });
    test('accepte un nom valide', () {
      expect(Validators.displayName('Ahmed'), isNull);
    });
  });

  group('Validators.itemName', () {
    test('refuse un nom vide', () {
      expect(Validators.itemName('  '), isNotNull);
    });
    test('refuse plus de 60 caractères', () {
      expect(Validators.itemName('a' * 61), isNotNull);
    });
    test('accepte un nom valide', () {
      expect(Validators.itemName('Yaourt nature'), isNull);
    });
  });
}