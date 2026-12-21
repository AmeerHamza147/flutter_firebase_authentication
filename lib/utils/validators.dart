class Validators {
  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim())) return 'Enter a valid email';
    return null;
  }
  static String? loginPassword(String? v) => v == null || v.isEmpty ? 'Password is required' : null;
  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Add an uppercase letter';
    if (!RegExp(r'[a-z]').hasMatch(v)) return 'Add a lowercase letter';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Add a number';
    if (!RegExp(r'[^a-zA-Z0-9\s]').hasMatch(v)) return 'Add a special character';
    return null;
  }
  static String? confirm(String? v, String password) => v == null || v.isEmpty ? 'Confirm password' : v != password ? 'Passwords do not match' : null;
  static String? phone(String? v) => v == null || !RegExp(r'^03[0-9]{9}$').hasMatch(v.trim()) ? 'Enter 11 digits starting with 03' : null;
  static String? otp(String? v) => v == null || !RegExp(r'^[0-9]{6}$').hasMatch(v.trim()) ? 'Enter a 6-digit OTP' : null;
}
