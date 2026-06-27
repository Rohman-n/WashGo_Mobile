class Validators {
  // Phone number validator (Indonesia format)
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nomor HP wajib diisi';
    }

    // Remove spaces and dashes
    final cleanNumber = value.replaceAll(RegExp(r'[\s-]'), '');

    // Check if starts with 08 or 628
    if (!cleanNumber.startsWith('08') && !cleanNumber.startsWith('628')) {
      return 'Nomor HP harus diawali 08 atau 628';
    }

    // Check length (10-13 digits for 08xxx, 12-15 for 628xxx)
    if (cleanNumber.startsWith('08')) {
      if (cleanNumber.length < 10 || cleanNumber.length > 13) {
        return 'Nomor HP tidak valid (10-13 digit)';
      }
    } else if (cleanNumber.startsWith('628')) {
      if (cleanNumber.length < 12 || cleanNumber.length > 15) {
        return 'Nomor HP tidak valid (12-15 digit)';
      }
    }

    // Check if only contains numbers
    if (!RegExp(r'^[0-9]+$').hasMatch(cleanNumber)) {
      return 'Nomor HP hanya boleh berisi angka';
    }

    return null;
  }

  // Password validator
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password wajib diisi';
    }

    if (value.length < 8) {
      return 'Password minimal 8 karakter';
    }

    return null;
  }

  // Password confirmation validator
  static String? validatePasswordConfirmation(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password wajib diisi';
    }

    if (value != password) {
      return 'Password tidak cocok';
    }

    return null;
  }

  // Name validator
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nama lengkap wajib diisi';
    }

    if (value.length < 3) {
      return 'Nama minimal 3 karakter';
    }

    return null;
  }

  // Email validator (optional)
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Email is optional
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value)) {
      return 'Email tidak valid';
    }

    return null;
  }

  // OTP validator
  static String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kode OTP wajib diisi';
    }

    if (value.length != 6) {
      return 'Kode OTP harus 6 digit';
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'Kode OTP hanya boleh berisi angka';
    }

    return null;
  }

  // Format phone number for display
  static String formatPhoneNumber(String phoneNumber) {
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[\s-]'), '');
    
    if (cleanNumber.startsWith('628')) {
      return '0${cleanNumber.substring(2)}';
    }
    
    return cleanNumber;
  }

  // Format phone number for API (convert to 628xxx format)
  static String formatPhoneNumberForApi(String phoneNumber) {
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[\s-]'), '');
    
    if (cleanNumber.startsWith('08')) {
      return '62${cleanNumber.substring(1)}';
    }
    
    return cleanNumber;
  }
}
