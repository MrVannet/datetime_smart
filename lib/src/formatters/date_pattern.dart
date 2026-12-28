/// One run of a date pattern: either literal text or a repeated field letter.
class DatePatternToken {
  /// Creates a literal token.
  const DatePatternToken.literal(this.text) : isField = false;

  /// Creates a field token such as `MM`.
  const DatePatternToken.field(this.text) : isField = true;

  /// Literal text, or the repeated field letter.
  final String text;

  /// Whether this is a field.
  final bool isField;

  /// Field letter.
  String get letter => text[0];

  /// Field width.
  int get width => text.length;
}

const int _maxCachedPatterns = 64;
final Map<String, List<DatePatternToken>> _cache = {};
final RegExp _letter = RegExp('[A-Za-z]');

/// Splits a CLDR date pattern into tokens. Results are cached (bounded).
List<DatePatternToken> tokenizeDatePattern(String pattern) {
  final cached = _cache[pattern];
  if (cached != null) return cached;

  final tokens = <DatePatternToken>[];
  final literal = StringBuffer();
  void flush() {
    if (literal.isEmpty) return;
    tokens.add(DatePatternToken.literal(literal.toString()));
    literal.clear();
  }

  var i = 0;
  while (i < pattern.length) {
    final char = pattern[i];
    if (char == "'") {
      if (i + 1 < pattern.length && pattern[i + 1] == "'") {
        literal.write("'");
        i += 2;
        continue;
      }
      i++;
      var closed = false;
      while (i < pattern.length) {
        if (pattern[i] == "'") {
          if (i + 1 < pattern.length && pattern[i + 1] == "'") {
            literal.write("'");
            i += 2;
            continue;
          }
          closed = true;
          i++;
          break;
        }
        literal.write(pattern[i++]);
      }
      if (!closed) throw FormatException('Unterminated quote', pattern);
    } else if (_letter.hasMatch(char)) {
      flush();
      final start = i;
      while (i < pattern.length && pattern[i] == char) {
        i++;
      }
      tokens.add(DatePatternToken.field(pattern.substring(start, i)));
    } else {
      literal.write(char);
      i++;
    }
  }
  flush();
  if (_cache.length >= _maxCachedPatterns) _cache.remove(_cache.keys.first);
  return _cache[pattern] = List.unmodifiable(tokens);
}
