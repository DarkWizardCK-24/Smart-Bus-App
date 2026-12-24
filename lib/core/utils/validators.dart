/// Form field validators. They return the error to show, or null when valid.
library;

String? validateEmail(String? v) {
  final s = v?.trim() ?? '';
  if (s.isEmpty) return 'Enter your email';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) return 'Enter a valid email';
  return null;
}

String? validatePassword(String? v) {
  if ((v ?? '').length < 8) return 'Use at least 8 characters';
  return null;
}

String? validateName(String? v) => (v ?? '').trim().isEmpty ? 'Enter your name' : null;

String? validateOptionalPhone(String? v) {
  final s = (v ?? '').trim();
  return s.isEmpty || RegExp(r'^\+?[0-9 ]{7,20}$').hasMatch(s) ? null : 'Enter a valid phone number';
}
