class TranslationResponse {
  const TranslationResponse(this.text, this.sourceLanguage);
  final String text;
  final String sourceLanguage; // detected, such as "fr"
}
