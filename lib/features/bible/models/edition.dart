/// A language's Bible: its one translation, how many times every verse has been voiced (finished
/// Bibles), and how far the current round has come. A finished Bible starts again at Genesis 1:1.
class Edition {
  const Edition({
    required this.language,
    required this.translation,
    required this.finished,
    required this.percentVoiced,
  });

  static const totalVerses = 31102;

  final String language;
  final String translation;
  final int finished;

  /// How much of the current round has a voice.
  final int percentVoiced;

  int get round => finished + 1;
  int get voicedVerses => (totalVerses * percentVoiced / 100).round();
}
