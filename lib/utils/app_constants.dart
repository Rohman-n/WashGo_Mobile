import 'package:flutter/material.dart';

class AppConstants {
  // Colors
  static const Color primaryColor = Color(0xFF1A56A0);
  static const Color primaryDarkColor = Color(0xFF0D3B7A);
  static const Color accentColor = Color(0xFF00BCD4);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFFC107);
  static const Color errorColor = Color(0xFFF44336);
  static const Color greyLight = Color(0xFFF5F5F5);
  static const Color greyMedium = Color(0xFFBDBDBD);
  static const Color greyDark = Color(0xFF616161);
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color borderColor = Color(0xFFE0E0E0);

  // Sizing
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingExtraLarge = 32.0;

  static const double borderRadiusSmall = 4.0;
  static const double borderRadiusMedium = 8.0;
  static const double borderRadiusLarge = 12.0;

  static const double buttonHeightSmall = 40.0;
  static const double buttonHeightMedium = 48.0;
  static const double buttonHeightLarge = 56.0;

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration otpResendTimeout = Duration(seconds: 60);

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String userIdKey = 'user_id';
  static const String userRoleKey = 'user_role';
  static const String phoneKey = 'user_phone';
  static const String lastLoginKey = 'last_login';

  // Messages
  static const String errorNetwork = 'Tidak dapat terhubung ke server';
  static const String errorTimeout = 'Koneksi timeout';
  static const String errorInvalid = 'Data tidak valid';
  static const String errorUnauthorized = 'Anda tidak terautentikasi';
  static const String errorForbidden = 'Anda tidak memiliki akses';
  static const String errorNotFound = 'Data tidak ditemukan';
  static const String errorServer = 'Terjadi kesalahan pada server';
  static const String errorUnknown = 'Terjadi kesalahan yang tidak diketahui';
  static const String successRegister = 'Registrasi berhasil!';
  static const String successLogin = 'Login berhasil!';
  static const String successLogout = 'Logout berhasil!';
  static const String successOtpSend = 'OTP berhasil dikirim';
  static const String successOtpVerify = 'OTP berhasil diverifikasi';

  // Routes
  static const String routeSplash = '/';
  static const String routeLogin = '/login';
  static const String routeRegister = '/register';
  static const String routeOtp = '/otp';
  static const String routeHome = '/home';

  // API Response Fields
  static const String statusSuccess = 'success';
  static const String statusError = 'error';
}

class RegexPatterns {
  static final phonePattern = RegExp(r'^(?:0\d{9,}|62\d{9,}|\+62\d{9,})$');
  static final emailPattern = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  static final alphanumeric = RegExp(r'^[a-zA-Z0-9]+$');
  static final digitOnly = RegExp(r'^[0-9]+$');
  static final alphabetOnly = RegExp(r'^[a-zA-Z\s]+$');
}
