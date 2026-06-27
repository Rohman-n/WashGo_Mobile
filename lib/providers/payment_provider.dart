import 'dart:async';
import 'package:flutter/material.dart';
import '../models/payment.dart';
import '../models/order.dart';
import '../services/payment_service.dart';

class PaymentProvider extends ChangeNotifier {
  PaymentResponse? _paymentData;
  PaymentStatusResponse? _paymentStatus;
  Order? _orderData;
  
  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _isPolling = false;
  String? _errorMessage;
  
  Timer? _pollingTimer;
  int _pollCount = 0;
  static const int _maxPollAttempts = 120; // 10 menit (120 * 5 detik)

  // Getters
  PaymentResponse? get paymentData => _paymentData;
  PaymentStatusResponse? get paymentStatus => _paymentStatus;
  Order? get orderData => _orderData;
  
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get isPolling => _isPolling;
  String? get errorMessage => _errorMessage;

  // ==== FETCH PAYMENT DATA ====

  /// Ambil detail pembayaran
  Future<void> fetchPaymentData(int orderId) async {
    _isLoading = true;
    notifyListeners();

    final result = await PaymentService.getPaymentDetail(orderId);

    if (result.success && result.payment != null) {
      _paymentData = result.payment;
      _errorMessage = null;
    } else {
      _errorMessage = result.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Set order data untuk ditampilkan di success page
  void setOrderData(Order order) {
    _orderData = order;
    notifyListeners();
  }

  // ==== POLLING STATUS ====

  /// Mulai polling status pembayaran
  void startPolling(int orderId) {
    if (_isPolling) return;

    _isPolling = true;
    _pollCount = 0;
    notifyListeners();

    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      await _checkPaymentStatus(orderId);
    });

    // Check immediately juga
    _checkPaymentStatus(orderId);
  }

  /// Stop polling
  void stopPolling() {
    _pollingTimer?.cancel();
    _isPolling = false;
    _pollCount = 0;
    notifyListeners();
  }

  /// Check status internal (untuk polling)
  Future<void> _checkPaymentStatus(int orderId) async {
    _pollCount++;

    // Stop jika sudah mencapai max attempts
    if (_pollCount > _maxPollAttempts) {
      stopPolling();
      _errorMessage = 'Waktu pembayaran habis, silakan coba lagi';
      notifyListeners();
      return;
    }

    final result = await PaymentService.checkPaymentStatus(orderId);

    if (result.success && result.status != null) {
      _paymentStatus = result.status;

      // Jika pembayaran berhasil, stop polling
      if (_paymentStatus?.status == PaymentStatus.paid) {
        stopPolling();
      }
    }

    notifyListeners();
  }

  // ==== REFRESH QR CODE ====

  /// Refresh QR code
  Future<void> refreshQRCode(int orderId) async {
    _isRefreshing = true;
    notifyListeners();

    final result = await PaymentService.refreshQRCode(orderId);

    if (result.success && result.payment != null) {
      _paymentData = result.payment;
      _errorMessage = null;
    } else {
      _errorMessage = result.message;
    }

    _isRefreshing = false;
    notifyListeners();
  }

  // ==== CONFIRM PAYMENT ====

  /// Konfirmasi pembayaran manual
  Future<bool> confirmPayment(int orderId, String? referenceNumber) async {
    _isLoading = true;
    notifyListeners();

    final result = await PaymentService.confirmPayment(orderId, referenceNumber);

    if (result.success) {
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result.message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ==== UTILITIES ====

  /// Get payment method label
  String getPaymentMethodLabel(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.qris:
        return 'QRIS';
      case PaymentMethod.gopay:
        return 'GoPay';
      case PaymentMethod.ovo:
        return 'OVO';
      case PaymentMethod.transfer_bank:
        return 'Transfer Bank';
    }
  }

  /// Check apakah QR code sudah expired
  bool isQRExpired() {
    if (_paymentData?.expiredAt == null) return false;
    return DateTime.now().isAfter(_paymentData!.expiredAt!);
  }

  /// Get sisa waktu QR code dalam detik
  int getQRRemainingSeconds() {
    if (_paymentData?.expiredAt == null) return 0;
    final remaining = _paymentData!.expiredAt!.difference(DateTime.now());
    return remaining.inSeconds > 0 ? remaining.inSeconds : 0;
  }

  /// Get sisa waktu QR code format HH:MM:SS
  String getQRRemainingTime() {
    final seconds = getQRRemainingSeconds();
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  // ==== CLEANUP ====

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }

  /// Reset semua data
  void resetPayment() {
    _paymentData = null;
    _paymentStatus = null;
    _orderData = null;
    _errorMessage = null;
    stopPolling();
  }
}
