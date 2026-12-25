const _accented =
    'àáâãäåāăąçćĉċčďđèéêëēĕėęěĝğġģĥħìíîïĩīĭįıĵķĺļľŀłñńņňòóôõöøōŏőŕŗřśŝşšţťŧùúûüũūŭůűųŵýÿŷźżž';
const _plain =
    'aaaaaaaaacccccddeeeeeeeeegggghhiiiiiiiiijklllllnnnnooooooooorrrsssstttuuuuuuuuuuwyyyzzz';
final _notLetterOrDigit = RegExp(r'[^\p{L}\p{N}]', unicode: true);

/// Letters and digits only, without accents or capitals: "Été !" becomes "ete".
String comparableText(String text) {
  final folded = text
      .toLowerCase()
      .replaceAll('œ', 'oe')
      .replaceAll('æ', 'ae')
      .replaceAll('ß', 'ss')
      .split('')
      .map((character) {
        final index = _accented.indexOf(character);
        return index < 0 ? character : _plain[index];
      })
      .join();
  return folded.replaceAll(_notLetterOrDigit, '');
}
