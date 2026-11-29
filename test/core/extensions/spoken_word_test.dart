import 'package:flutter_test/flutter_test.dart';
import 'package:mesmots/core/extensions/spoken_word.dart';

void main() {
  group('spoken', () {
    test('gives a word the engine misreads a phonetic spelling', () {
      // Act / Assert
      expect('gaiment'.spoken, 'gaimant');
      expect('Gaiment'.spoken, 'gaimant');
    });

    test('leaves other words as they are', () {
      // Act / Assert
      expect('vraiment'.spoken, 'vraiment');
      expect('ils aiment'.spoken, 'ils aiment');
    });
  });
}
