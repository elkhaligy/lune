// French joins these to the next word: "l'amour", "qu'il".
final _elision = RegExp(r"^(?:l|d|j|m|t|s|c|n|qu)['’]");
// Preserve trailing combining marks (such as Arabic tashkeel) while stripping
// surrounding punctuation.
final _edges = RegExp(r'^[^\p{L}\p{N}]+|[^\p{L}\p{N}\p{Mn}]+$', unicode: true);

/// The dictionary word in a piece of a lyric line: "L'été," becomes "été".
String cleanWord(String token) => token
    .replaceAll('\u0640', '') // Arabic tatweel (kashida)
    .toLowerCase()
    .replaceAll(_edges, '')
    .replaceFirst(_elision, '');
