/// Letters of the right-to-left scripts: Hebrew and Arabic (which also covers Persian and Kurdish).
final _rightToLeft = RegExp(r'[\p{Script=Hebrew}\p{Script=Arabic}]', unicode: true);

/// FIRST STRONG ISOLATE and POP DIRECTIONAL ISOLATE: the text between them is laid out on its own.
final _isolateStart = String.fromCharCode(0x2068);
final _isolateEnd = String.fromCharCode(0x2069);

/// [text] wrapped in Unicode isolates when it holds right-to-left letters, so what follows it in an
/// English sentence keeps its place: "You voiced التكوين 1:1", not "You voiced 1:1 التكوين".
String isolateDirection(String text) => _rightToLeft.hasMatch(text) ? [_isolateStart, text, _isolateEnd].join() : text;
