import 'package:flutter/material.dart';
import '../services/worker_service.dart';

class WorkerProfileProvider extends ChangeNotifier {
  final WorkerService _workerService = WorkerService();

  bool _isLoading = false;
  String? _errorMessage;
  
  int _totalSelesai = 0;
  int _bulanIni = 0;
  double _penerimaan = 0;
  double _rating = 0.0;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  int get totalSelesai => _totalSelesai;
  int get bulanIni => _bulanIni;
  double get penerimaan => _penerimaan;
  double get rating => _rating;

  Future<void> loadProfileStats() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final stats = await _workerService.getStatsByPeriod('all');
      
      if (stats.isNotEmpty) {
        _totalSelesai = int.tryParse(stats['total_selesai']?.toString() ?? '0') ?? 0;
        _bulanIni = int.tryParse(stats['bulan_ini']?.toString() ?? '0') ?? 0;
        _penerimaan = double.tryParse(stats['penerimaan']?.toString() ?? '0') ?? 0;
        _rating = double.tryParse(stats['rating']?.toString() ?? '0') ?? 0.0;
      } else {
        // Fallback or use default 0
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat statistik profil: $e';
      print(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
