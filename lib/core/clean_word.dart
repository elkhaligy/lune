// French joins these to the next word: "l'amour", "qu'il".
final _elision = RegExp(r"^(?:l|d|j|m|t|s|c|n|qu)['’]");
final _edges = RegExp(r'^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$', unicode: true);

/// The dictionary word in a piece of a lyric line: "L'été," becomes "été".
String cleanWord(String token) =>
    token.toLowerCase().replaceAll(_edges, '').replaceFirst(_elision, '');
