import 'package:flutter_test/flutter_test.dart';
import 'package:mesmots/core/utils/string_utils.dart';

void main() {
  group('normalizeWord', () {
    test('turns typographic apostrophes into straight ones', () {
      for (final apostrophe in ['’', '‘', 'ʼ', '´', '`']) {
        // Act
        final word = normalizeWord('aujourd${apostrophe}hui');

        // Assert
        expect(word, "aujourd'hui", reason: apostrophe);
      }
    });

    test('turns typographic hyphens and spaces into plain ones', () {
      // Act / Assert
      expect(normalizeWord('arc‐en‑ciel'), 'arc-en-ciel');
      expect(normalizeWord('pomme de terre'), 'pomme de terre');
    });

    test('composes decomposed accents', () {
      // Act / Assert
      expect(normalizeWord('école'), 'école');
    });

    test('leaves a plain word unchanged', () {
      // Act / Assert
      expect(normalizeWord("c'est"), "c'est");
    });
  });

  group('normalizedEquals', () {
    test('treats straight and typographic apostrophes as the same', () {
      // Act / Assert
      expect(normalizedEquals("aujourd'hui", 'aujourd’hui'), isTrue);
      expect(normalizedEquals('L’École', "l'école"), isTrue);
    });

    test('still tells different words apart', () {
      // Act / Assert
      expect(normalizedEquals("c'est", 'cest'), isFalse);
    });
  });

  group('gridLetters', () {
    test('drops apostrophes, hyphens and spaces of any kind', () {
      // Act / Assert
      expect('aujourd’hui'.gridLetters.join(), 'AUJOURDHUI');
      expect("l'école".gridLetters.join(), 'LÉCOLE');
      expect('arc‑en-ciel'.gridLetters.join(), 'ARCENCIEL');
      expect('pomme de terre'.gridLetters.join(), 'POMMEDETERRE');
    });
  });

  group('cleanWord', () {
    test('removes the period an iPhone adds after a double space', () {
      // Act / Assert
      expect(cleanWord('chat.'), 'chat');
      expect(cleanWord('  Chat. '), 'chat');
    });

    test('removes punctuation, digits and emoji', () {
      // Act / Assert
      expect(cleanWord('café !'), 'café');
      expect(cleanWord('cheval,'), 'cheval');
      expect(cleanWord('2 chats'), 'chats');
      expect(cleanWord('chat 🐱'), 'chat');
    });

    test('keeps French letters, œ, hyphens and apostrophes', () {
      // Act / Assert
      expect(cleanWord('Cœur'), 'cœur');
      expect(cleanWord('Noël'), 'noël');
      expect(cleanWord('arc-en-ciel'), 'arc-en-ciel');
      expect(cleanWord('aujourd’hui'), "aujourd'hui");
    });

    test('collapses and trims spaces, hyphens and apostrophes', () {
      // Act / Assert
      expect(cleanWord('pomme  de   terre'), 'pomme de terre');
      expect(cleanWord("-'chat'-"), 'chat');
    });

    test('writes foreign letters with the closest French one', () {
      // Act / Assert
      expect(cleanWord('piñata'), 'pinata');
    });

    test('returns an empty string when nothing can be typed', () {
      // Act / Assert
      expect(cleanWord('🐱 !'), isEmpty);
    });
  });
}
