class ValidationUtils {
  // Validasi nomor HP Indonesia
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nomor HP tidak boleh kosong';
    }

    // Hapus karakter non-digit
    final cleanedPhone = value.replaceAll(RegExp(r'[^\d]'), '');

    // Validasi format Indonesia: 08xx atau 628xx
    if (cleanedPhone.startsWith('08') && cleanedPhone.length >= 10) {
      return null; // Valid
    } else if (cleanedPhone.startsWith('628') && cleanedPhone.length >= 12) {
      return null; // Valid (dengan kode negara)
    } else if (cleanedPhone.startsWith('+628') && cleanedPhone.length >= 13) {
      return null; // Valid (dengan + dan kode negara)
    }

    return 'Format nomor HP harus 08xx atau 628xx (min 10 digit)';
  }

  // Normalkan nomor HP ke format standard (08xx)
  static String normalizePhoneNumber(String phone) {
    final cleanedPhone = phone.replaceAll(RegExp(r'[^\d]'), '');

    if (cleanedPhone.startsWith('62')) {
      // Convert 628xx to 08xx
      return '0${cleanedPhone.substring(2)}';
    } else if (cleanedPhone.startsWith('8')) {
      // Add leading 0
      return '0$cleanedPhone';
    }

    return cleanedPhone;
  }

  // Validasi password
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password tidak boleh kosong';
    }

    if (value.length < 8) {
      return 'Password minimal 8 karakter';
    }

    // Optional: tambahkan validasi strength
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password harus mengandung huruf kecil';
    }

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password harus mengandung huruf besar';
    }

    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password harus mengandung angka';
    }

    return null;
  }

  // Validasi password simple (hanya panjang minimal)
  static String? validatePasswordSimple(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password tidak boleh kosong';
    }

    if (value.length < 8) {
      return 'Password minimal 8 karakter';
    }

    return null;
  }

  // Validasi konfirmasi password
  static String? validatePasswordConfirmation(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password tidak boleh kosong';
    }

    if (value != password) {
      return 'Password tidak cocok';
    }

    return null;
  }

  // Validasi nama lengkap
  static String? validateFullName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nama lengkap tidak boleh kosong';
    }

    if (value.length < 3) {
      return 'Nama lengkap minimal 3 karakter';
    }

    if (value.length > 100) {
      return 'Nama lengkap maksimal 100 karakter';
    }

    // Validasi hanya huruf, spasi, dan tanda baca
    if (!RegExp(r'^[a-zA-Z\s\-\.]+$').hasMatch(value)) {
      return 'Nama hanya boleh mengandung huruf, spasi, dan tanda baca';
    }

    return null;
  }

  // Validasi email
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email tidak boleh kosong';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value)) {
      return 'Format email tidak valid';
    }

    return null;
  }

  // Validasi OTP (6 digit)
  static String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'OTP tidak boleh kosong';
    }

    if (!RegExp(r'^[0-9]{6}$').hasMatch(value)) {
      return 'OTP harus 6 digit';
    }

    return null;
  }

  // Check jika ada spasi di password
  static bool hasSpaces(String value) {
    return value.contains(RegExp(r'\s'));
  }
}
