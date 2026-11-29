/// How a word is written for the text-to-speech engine, when its own
/// spelling makes the engine say it wrong.
///
/// Some voices read a word ending in "-ment" as a verb with a silent
/// ending ("gaiment" said "gaime", like "ils aiment"). The spoken form is
/// never shown, so a phonetic spelling is safe here.
extension SpokenWord on String {
  static const _spoken = {
    'gaiment': 'gaimant',
  };

  /// This word as the engine should read it.
  String get spoken => _spoken[toLowerCase()] ?? this;
}
