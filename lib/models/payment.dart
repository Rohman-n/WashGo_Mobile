enum PaymentMethod {
  qris,
  gopay,
  ovo,
  transfer_bank,
}

enum PaymentStatus {
  pending,
  paid,
  failed,
  expired,
}

class PaymentResponse {
  final String method;
  final double amount;
  final String? qrCodeUrl;
  final BankInfo? bankInfo;
  final DateTime? expiredAt;
  final String? phoneNumber;
  final List<String>? steps;

  PaymentResponse({
    required this.method,
    required this.amount,
    this.qrCodeUrl,
    this.bankInfo,
    this.expiredAt,
    this.phoneNumber,
    this.steps,
  });

  factory PaymentResponse.fromJson(Map<String, dynamic> json) {
    return PaymentResponse(
      method: json['method'] ?? 'qris',
      amount: (json['amount'] ?? 0).toDouble(),
      qrCodeUrl: json['qr_code_url'],
      bankInfo: json['bank_info'] != null
          ? BankInfo.fromJson(json['bank_info'])
          : null,
      expiredAt: json['expired_at'] != null
          ? DateTime.parse(json['expired_at'])
          : null,
      phoneNumber: json['phone_number'],
      steps: json['steps'] != null ? List<String>.from(json['steps']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'method': method,
      'amount': amount,
      'qr_code_url': qrCodeUrl,
      'bank_info': bankInfo?.toJson(),
      'expired_at': expiredAt?.toIso8601String(),
      'phone_number': phoneNumber,
      'steps': steps,
    };
  }

  PaymentMethod getPaymentMethod() {
    switch (method.toLowerCase()) {
      case 'qris':
        return PaymentMethod.qris;
      case 'gopay':
        return PaymentMethod.gopay;
      case 'ovo':
        return PaymentMethod.ovo;
      case 'transfer_bank':
      case 'bank_transfer':
        return PaymentMethod.transfer_bank;
      default:
        return PaymentMethod.qris;
    }
  }
}

class BankInfo {
  final String bankName;
  final String accountNumber;
  final String accountHolder;
  final double amount;
  final String? uniqueCode;

  BankInfo({
    required this.bankName,
    required this.accountNumber,
    required this.accountHolder,
    required this.amount,
    this.uniqueCode,
  });

  factory BankInfo.fromJson(Map<String, dynamic> json) {
    return BankInfo(
      bankName: json['bank_name'] ?? '',
      accountNumber: json['account_number'] ?? '',
      accountHolder: json['account_holder'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      uniqueCode: json['unique_code'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bank_name': bankName,
      'account_number': accountNumber,
      'account_holder': accountHolder,
      'amount': amount,
      'unique_code': uniqueCode,
    };
  }

  double getTotalAmount() {
    if (uniqueCode != null) {
      return amount + int.parse(uniqueCode!);
    }
    return amount;
  }
}

class PaymentStatusResponse {
  final PaymentStatus status;
  final String? message;
  final DateTime? paidAt;
  final String? referenceNumber;

  PaymentStatusResponse({
    required this.status,
    this.message,
    this.paidAt,
    this.referenceNumber,
  });

  factory PaymentStatusResponse.fromJson(Map<String, dynamic> json) {
    return PaymentStatusResponse(
      status: _parseStatus(json['status']),
      message: json['message'],
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at']) : null,
      referenceNumber: json['reference_number'],
    );
  }

  static PaymentStatus _parseStatus(String? value) {
    switch (value?.toLowerCase()) {
      case 'paid':
      case 'success':
        return PaymentStatus.paid;
      case 'failed':
        return PaymentStatus.failed;
      case 'expired':
        return PaymentStatus.expired;
      case 'pending':
      default:
        return PaymentStatus.pending;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status.name,
      'message': message,
      'paid_at': paidAt?.toIso8601String(),
      'reference_number': referenceNumber,
    };
  }
}
