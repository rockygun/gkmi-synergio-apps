/// Input validation rules for authentication
class ValidationResult {
  final bool isValid;
  final List<String> errors;

  ValidationResult({required this.isValid, required this.errors});

  bool get hasErrors => errors.isNotEmpty;
}

class InputValidator {
  /// Validate username according to rules:
  /// - 6-12 characters
  /// - At least 1 digit
  /// - No spaces allowed
  static ValidationResult validateUsername(String username) {
    final errors = <String>[];

    if (username.isEmpty) {
      return ValidationResult(isValid: false, errors: ['Username tidak boleh kosong']);
    }

    // Check length
    if (username.length < 6) {
      errors.add('Username harus terdiri dari 6-12 karakter');
    }
    if (username.length > 12) {
      errors.add('Username harus terdiri dari 6-12 karakter');
    }

    // Check for at least one digit
    if (!RegExp(r'[0-9]').hasMatch(username)) {
      errors.add('Username harus terdapat minimal 1 angka');
    }

    // Check for spaces
    if (username.contains(' ')) {
      errors.add('Username tidak boleh mengandung spasi');
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }

  /// Validate password according to rules:
  /// - 8-15 characters
  /// - At least 1 digit
  /// - At least 1 uppercase letter
  /// - At least 1 symbol
  /// - No spaces allowed
  static ValidationResult validatePassword(String password) {
    final errors = <String>[];

    if (password.isEmpty) {
      return ValidationResult(isValid: false, errors: ['Kata sandi tidak boleh kosong']);
    }

    // Check length
    if (password.length < 8 || password.length > 15) {
      errors.add('Kata sandi harus terdiri dari 8-15 karakter');
    }

    // Check for digit
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      errors.add('Kata sandi harus terdapat minimal 1 angka');
    }

    // Check for uppercase
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      errors.add('Kata sandi harus terdapat minimal 1 huruf kapital');
    }

    // Check for symbol/punctuation
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
      errors.add('Kata sandi harus terdapat minimal 1 simbol');
    }

    // Check for spaces
    if (password.contains(' ')) {
      errors.add('Kata sandi tidak boleh mengandung spasi');
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }

  /// Check if password and confirm match
  static ValidationResult validatePasswordMatch(
    String password,
    String confirmPassword,
  ) {
    if (password != confirmPassword) {
      return ValidationResult(
        isValid: false,
        errors: ['Kata sandi tidak sesuai'],
      );
    }
    return ValidationResult(isValid: true, errors: []);
  }
}
