/// Utility functions for French string handling with proper accent support.
///
/// Handles Unicode normalization (NFC) to ensure accented characters
/// are stored and compared consistently, regardless of how the keyboard
/// sends them (composed vs decomposed form).
library;

import 'package:characters/characters.dart';

/// Map of common NFD (decomposed) sequences to their NFC (composed) equivalents.
/// Covers all French accented characters.
const _nfdToNfc = {
  'a\u0300': 'à',
  'a\u0301': 'á',
  'a\u0302': 'â',
  'a\u0308': 'ä',
  'c\u0327': 'ç',
  'e\u0300': 'è',
  'e\u0301': 'é',
  'e\u0302': 'ê',
  'e\u0308': 'ë',
  'i\u0300': 'ì',
  'i\u0302': 'î',
  'i\u0308': 'ï',
  'o\u0300': 'ò',
  'o\u0302': 'ô',
  'o\u0308': 'ö',
  'u\u0300': 'ù',
  'u\u0301': 'ú',
  'u\u0302': 'û',
  'u\u0308': 'ü',
  'y\u0308': 'ÿ',
  // Uppercase variants
  'A\u0300': 'À',
  'A\u0301': 'Á',
  'A\u0302': 'Â',
  'A\u0308': 'Ä',
  'C\u0327': 'Ç',
  'E\u0300': 'È',
  'E\u0301': 'É',
  'E\u0302': 'Ê',
  'E\u0308': 'Ë',
  'I\u0300': 'Ì',
  'I\u0302': 'Î',
  'I\u0308': 'Ï',
  'O\u0300': 'Ò',
  'O\u0302': 'Ô',
  'O\u0308': 'Ö',
  'U\u0300': 'Ù',
  'U\u0301': 'Ú',
  'U\u0302': 'Û',
  'U\u0308': 'Ü',
  'Y\u0308': 'Ÿ',
};

/// Regex matching Unicode combining diacritical marks (U+0300-U+036F).
final _combiningMarks = RegExp('[\u0300-\u036F]');

/// Normalize a string to NFC form for consistent French accent handling.
///
/// Converts decomposed characters (e + combining accent) to their
/// precomposed equivalents (é). This ensures consistent storage
/// and comparison regardless of keyboard input method.
String normalizeNFC(String input) {
  if (!_combiningMarks.hasMatch(input)) return input;

  var result = input;
  for (final entry in _nfdToNfc.entries) {
    result = result.replaceAll(entry.key, entry.value);
  }
  return result;
}

/// Typographic signs keyboards insert in place of the plain ones the app
/// stores and the child keyboard types: the iOS keyboard turns ' into ’,
/// and text pasted from a document may hold non-breaking hyphens or spaces.
const _typographicSigns = {
  '’': "'", // right single quotation mark
  '‘': "'", // left single quotation mark
  'ʼ': "'", // modifier letter apostrophe
  '´': "'", // acute accent
  '`': "'", // grave accent
  '\u2010': '-', // hyphen
  '\u2011': '-', // non-breaking hyphen
  '\u00A0': ' ', // no-break space
  '\u202F': ' ', // narrow no-break space
};

final _typographicSign = RegExp('[${_typographicSigns.keys.join()}]');

/// Normalize a word for storage and comparison: NFC accents, and plain
/// apostrophes, hyphens and spaces ("aujourd’hui" -> "aujourd'hui").
String normalizeWord(String input) => normalizeNFC(input)
    .replaceAllMapped(_typographicSign, (m) => _typographicSigns[m[0]]!);

/// Letters from other languages, written with the closest French letter:
/// the child keyboard cannot type them.
const _foreignLetters = {
  'á': 'a',
  'ã': 'a',
  'å': 'a',
  'ì': 'i',
  'í': 'i',
  'ò': 'o',
  'ó': 'o',
  'õ': 'o',
  'ø': 'o',
  'ú': 'u',
  'ñ': 'n',
  'ý': 'y',
  'ß': 'ss',
};

/// What a word may hold once cleaned: the letters the child keyboard can
/// type, space, hyphen and apostrophe.
final _notWordChar = RegExp("[^a-zàâäçéèêëîïôöùûüÿœæ' -]");
final _repeatedSeparators = RegExp(r"([ '-])[ '-]*");
final _edgeSeparators = RegExp(r"^[ '-]+|[ '-]+$");

/// Clean a word a parent typed or pasted so every game can be played with
/// it: [normalizeWord], lowercase, foreign letters written in French, and
/// what the child keyboard cannot type removed (the period an iPhone adds
/// after a double space, other punctuation, digits, emoji). Separators are
/// collapsed and trimmed: "  Chat. " -> "chat", "pomme  de terre" ->
/// "pomme de terre". Returns an empty string when nothing is left.
String cleanWord(String input) {
  final lower = normalizeWord(input).toLowerCase();
  final buffer = StringBuffer();
  for (final c in lower.characters) {
    buffer.write(_foreignLetters[c] ?? c);
  }
  return buffer
      .toString()
      .replaceAll(_notWordChar, '')
      .replaceAllMapped(_repeatedSeparators, (m) => m[1]!)
      .replaceAll(_edgeSeparators, '');
}

/// Split a string into grapheme clusters (visual characters).
///
/// Unlike `split('')` which splits by UTF-16 code units,
/// this correctly handles accented characters that may be
/// represented as multiple code units (NFD form).
///
/// Example: 'école' → ['é', 'c', 'o', 'l', 'e']
List<String> splitGraphemes(String input) {
  return input.characters.toList();
}

/// Get the number of visual characters (grapheme clusters) in a string.
int graphemeLength(String input) {
  return input.characters.length;
}

/// Get grapheme at a specific position.
String graphemeAt(String input, int index) {
  return input.characters.elementAt(index);
}

/// Compare two strings for equality after [normalizeWord] and lowercasing:
/// a straight and a typographic apostrophe are the same.
bool normalizedEquals(String a, String b) {
  return normalizeWord(a).toLowerCase() == normalizeWord(b).toLowerCase();
}

/// Extension on String for convenient access to normalization.
extension FrenchStringExtension on String {
  /// Normalize to NFC form.
  String get nfc => normalizeNFC(this);

  /// Normalize with [normalizeWord] (accents and typographic signs).
  String get normalized => normalizeWord(this);

  /// Clean with [cleanWord] (lowercase, only what the child can type).
  String get cleanedWord => cleanWord(this);

  /// Split into grapheme clusters.
  List<String> get graphemes => splitGraphemes(this);

  /// Number of visual characters.
  int get graphemeLen => graphemeLength(this);

  /// Uppercase letters used in letter grids (word search, crossword).
  ///
  /// Accents are kept (spelling matters); spaces, hyphens and apostrophes
  /// are dropped.
  List<String> get gridLetters => normalizeWord(this)
      .toUpperCase()
      .characters
      .where((c) => !_gridSeparators.contains(c))
      .toList();
}

/// Characters ignored when placing a word in a letter grid.
const _gridSeparators = {' ', '-', "'"};
