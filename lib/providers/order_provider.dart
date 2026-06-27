import 'package:flutter/material.dart';
import '../models/schedule_order_model.dart';
import '../models/package.dart';

class OrderProvider with ChangeNotifier {
  // Order data
  String? _vehicleType;
  int? _packageId;
  String? _packageName;
  double? _packagePrice;
  double? _latitude;
  double? _longitude;
  String? _address;
  String? _notes;
  DateTime? _scheduledAt;
  bool _isScheduled = false;
  String? _paymentMethod;

  // Getters
  String? get vehicleType => _vehicleType;
  int? get packageId => _packageId;
  String? get packageName => _packageName;
  double? get packagePrice => _packagePrice;
  double? get latitude => _latitude;
  double? get longitude => _longitude;
  String? get address => _address;
  String? get notes => _notes;
  DateTime? get scheduledAt => _scheduledAt;
  bool get isScheduled => _isScheduled;
  String? get paymentMethod => _paymentMethod;

  // Calculated values
  double get subtotal => _packagePrice ?? 0;
  double get serviceFee => subtotal * 0.05; // 5% service fee
  double get totalAmount => subtotal + serviceFee;
  double get serviceFeePercentage => 5.0;

  double getSubtotal() => subtotal;
  double getServiceFee() => serviceFee;
  double getTotal() => totalAmount;

  // Package info
  Package? get selectedPackage {
    if (_packageId == null || _packageName == null || _packagePrice == null) {
      return null;
    }
    return Package(
      id: _packageId!,
      name: _packageName!,
      description: '',
      price: _packagePrice!,
      durationMinutes: 0,
      vehicleTypes: [],
      items: [],
    );
  }

  String getVehicleTypeLabel() {
    if (_vehicleType == null) return '-';
    switch (_vehicleType!.toLowerCase()) {
      case 'mobil':
        return 'Mobil';
      case 'motor':
        return 'Motor';
      case 'truk':
      case 'truck':
        return 'Truk';
      default:
        return _vehicleType!;
    }
  }

  // Check if order is complete
  bool get isComplete {
    return _vehicleType != null &&
        _packageId != null &&
        _latitude != null &&
        _longitude != null &&
        _address != null &&
        _paymentMethod != null;
  }
  
  bool get isOrderValid => isComplete;

  // Set vehicle type
  void setVehicleType(String type) {
    _vehicleType = type;
    notifyListeners();
  }

  // Set package
  void setPackage({
    required int id,
    required String name,
    required double price,
  }) {
    _packageId = id;
    _packageName = name;
    _packagePrice = price;
    notifyListeners();
  }

  // Helper method for selecting package directly from Package model
  void setSelectedPackageFromPackage(dynamic package) {
    setPackage(
      id: package.id, 
      name: package.name, 
      price: package.price.toDouble()
    );
    if (package.vehicleTypes != null && package.vehicleTypes.isNotEmpty) {
      setVehicleType(package.vehicleTypes.first);
    }
  }

  // Set location
  void setLocation(
    double latitude,
    double longitude,
    String address, [
    String? notes,
  ]) {
    _latitude = latitude;
    _longitude = longitude;
    _address = address;
    if (notes != null) _notes = notes;
    notifyListeners();
  }

  // Set schedule
  void setSchedule(DateTime? dateTime) {
    _scheduledAt = dateTime;
    notifyListeners();
  }

  // Set is scheduled flag
  void setIsScheduled(bool value) {
    _isScheduled = value;
    if (!value) {
      _scheduledAt = null;
    }
    notifyListeners();
  }

  // Alias for setSchedule to fix analyze error
  void setScheduledTime(DateTime? time) {
    setSchedule(time);
  }

  // Set payment method
  void setPaymentMethod(String method) {
    _paymentMethod = method;
    notifyListeners();
  }

  // Set notes
  void setNotes(String? notes) {
    _notes = notes;
    notifyListeners();
  }

  // Get order data as Map
  Map<String, dynamic> toJson() {
    return {
      'vehicle_type': _vehicleType,
      'package_id': _packageId,
      'latitude': _latitude,
      'longitude': _longitude,
      'address': _address,
      'notes': _notes,
      'scheduled_at': _scheduledAt?.toIso8601String(),
      'payment_method': _paymentMethod,
      'total_amount': totalAmount,
    };
  }

  // Build OrderRequest
  OrderRequest buildOrderRequest() {
    return OrderRequest(
      packageId: _packageId ?? 0,
      vehicleType: _vehicleType ?? 'mobil',
      latitude: _latitude ?? 0.0,
      longitude: _longitude ?? 0.0,
      address: _address ?? '',
      notes: _notes,
      scheduledAt: _scheduledAt,
      paymentMethod: _paymentMethod ?? 'bank',
      isScheduled: _isScheduled,
    );
  }

  // Clear all data
  void clear() {
    _vehicleType = null;
    _packageId = null;
    _packageName = null;
    _packagePrice = null;
    _latitude = null;
    _longitude = null;
    _address = null;
    _notes = null;
    _scheduledAt = null;
    _isScheduled = false;
    _paymentMethod = null;
    notifyListeners();
  }
}
