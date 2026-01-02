/// Input validation rules for authentication
class ValidationResult {
  final bool isValid;
  final List<String> errors;

  ValidationResult({required this.isValid, required this.errors});

  bool get hasErrors => errors.isNotEmpty;
}

class InputValidator {
  /// Validate username according to rules:
  /// - 8-12 characters
  /// - Lowercase letters (a-z) and numbers (0-9) only
  /// - At least one number
  static ValidationResult validateUsername(String username) {
    final errors = <String>[];

    if (username.isEmpty) {
      return ValidationResult(isValid: false, errors: ['Username tidak boleh kosong']);
    }

    // Check length
    if (username.length < 8) {
      errors.add('Username minimal 8 karakter');
    }
    if (username.length > 12) {
      errors.add('Username maksimal 12 karakter');
    }

    // Check format (lowercase + digits only)
    if (!RegExp(r'^[a-z0-9]+$').hasMatch(username)) {
      errors.add('Username hanya boleh huruf kecil (a-z) dan angka (0-9)');
    }

    // Check for at least one digit
    if (!RegExp(r'[0-9]').hasMatch(username)) {
      errors.add('Username harus mengandung minimal 1 angka');
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }

  /// Validate password according to rules:
  /// - 8-16 characters
  /// - At least 1 uppercase letter (A-Z)
  /// - At least 1 lowercase letter (a-z)
  /// - At least 1 number (0-9)
  /// - At least 1 symbol/punctuation character
  static ValidationResult validatePassword(String password) {
    final errors = <String>[];

    if (password.isEmpty) {
      return ValidationResult(isValid: false, errors: ['Kata sandi tidak boleh kosong']);
    }

    // Check length
    if (password.length < 8) {
      errors.add('Kata sandi minimal 8 karakter');
    }
    if (password.length > 16) {
      errors.add('Kata sandi maksimal 16 karakter');
    }

    // Check for uppercase
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      errors.add('Kata sandi harus mengandung minimal 1 huruf besar (A-Z)');
    }

    // Check for lowercase
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      errors.add('Kata sandi harus mengandung minimal 1 huruf kecil (a-z)');
    }

    // Check for digit
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      errors.add('Kata sandi harus mengandung minimal 1 angka (0-9)');
    }

    // Check for symbol/punctuation
    if (!RegExp(r'[!@#$%^&*()_+\-=\[\]{}|;:,.<>?]').hasMatch(password)) {
      errors.add(
        'Kata sandi harus mengandung minimal 1 simbol (!@#\$%^&*()_+-=[]{}|;:,.<>?)',
      );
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
