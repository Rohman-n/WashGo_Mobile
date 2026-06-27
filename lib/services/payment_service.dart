import '../models/payment.dart';

class PaymentServiceResult {
  final bool success;
  final String? message;
  final PaymentResponse? payment;
  final PaymentStatusResponse? status;

  PaymentServiceResult({
    this.success = true,
    this.message,
    this.payment,
    this.status,
  });
}

class PaymentService {
  static Future<PaymentServiceResult> getPaymentDetail(int orderId) async {
    return PaymentServiceResult(
      success: true,
      payment: PaymentResponse(method: 'qris', amount: 0),
    );
  }

  static Future<PaymentServiceResult> checkPaymentStatus(int orderId) async {
    return PaymentServiceResult(
      success: true,
      status: PaymentStatusResponse(status: PaymentStatus.paid),
    );
  }

  static Future<PaymentServiceResult> refreshQRCode(int orderId) async {
    return PaymentServiceResult(
      success: true,
      payment: PaymentResponse(method: 'qris', amount: 0),
    );
  }

  static Future<PaymentServiceResult> confirmPayment(int orderId, String? referenceNumber) async {
    return PaymentServiceResult(success: true);
  }
}
