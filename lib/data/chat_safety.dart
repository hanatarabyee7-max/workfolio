/// Preview-only checks. A deployed service must repeat validation on the
/// server and enforce alert-scoped, audited access to private messages.
enum ChatSafetyReason { externalContact, paymentDetails, userReport }

ChatSafetyReason? checkChatMessage(String text) {
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
  for (var i = 0; i < 10; i++) {
    text = text
        .replaceAll(arabicDigits[i], '$i')
        .replaceAll(persianDigits[i], '$i');
  }
  final lower = text.toLowerCase();
  if (RegExp(
        r'\b[a-z]{2}\d{2}(?:[ ]?[a-z0-9]){11,30}\b',
        caseSensitive: false,
      ).hasMatch(text) ||
      RegExp(
        r'\b(?:iban|bank account|account number|card number|instapay|vodafone cash)\b|رقم الحساب|حساب بنكي|حساب البنك|انستا ?باي|فودافون كاش',
      ).hasMatch(lower)) {
    return ChatSafetyReason.paymentDetails;
  }
  if (RegExp(
        r'[\w.+-]+@[\w.-]+\.[a-z]{2,}',
        caseSensitive: false,
      ).hasMatch(text) ||
      RegExp(
        r'\b(?:wa\.me|t\.me|telegram\.me|api\.whatsapp\.com|m\.me|discord\.gg|signal\.me)/',
        caseSensitive: false,
      ).hasMatch(text) ||
      RegExp(
        r'\b(?:whatsapp|telegram|signal|discord|instagram)\s*(?:[:@]|handle\b|username\b)|(?:واتساب|تليجرام|تلغرام)\s*[:@]',
      ).hasMatch(lower)) {
    return ChatSafetyReason.externalContact;
  }
  // Require a phone-length digit run; normal amounts and short dates are allowed.
  for (final match in RegExp(r'\+?\d(?:[ \t().-]*\d){8,18}').allMatches(text)) {
    final count = match.group(0)!.replaceAll(RegExp(r'\D'), '').length;
    if (count >= 13 && count <= 19) return ChatSafetyReason.paymentDetails;
    if (count >= 9) return ChatSafetyReason.externalContact;
  }
  return null;
}
