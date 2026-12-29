const _accented =
    'àáâãäåāăąçćĉċčďđèéêëēĕėęěĝğġģĥħìíîïĩīĭįıĵķĺļľŀłñńņňòóôõöøōŏőŕŗřśŝşšţťŧùúûüũūŭůűųŵýÿŷźżž';
const _plain =
    'aaaaaaaaacccccddeeeeeeeeegggghhiiiiiiiiijklllllnnnnooooooooorrrsssstttuuuuuuuuuuwyyyzzz';
final _arabicAlef = RegExp('[أإآٱ]');
final _notLetterOrDigit = RegExp(r'[^\p{L}\p{N}]', unicode: true);

/// Letters and digits only, without accents, Arabic variants or capitals:
/// "Été !" becomes "ete", "Звёзды" matches "Звезды", "أنا" matches "انا".
String comparableText(String text) {
  final folded = text
      .replaceAll('\u0640', '') // Arabic tatweel (kashida)
      .toLowerCase()
      .replaceAll('œ', 'oe')
      .replaceAll('æ', 'ae')
      .replaceAll('ß', 'ss')
      .replaceAll('ё', 'е')
      .replaceAll(_arabicAlef, 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .split('')
      .map((character) {
        final index = _accented.indexOf(character);
        return index < 0 ? character : _plain[index];
      })
      .join();
  return folded.replaceAll(_notLetterOrDigit, '');
}
