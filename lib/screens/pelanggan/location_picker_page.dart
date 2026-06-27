import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../services/location_service.dart';
import 'widgets/order_stepper.dart';

class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key});

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  late GoogleMapController _mapController;
  
  // Location state
  LatLng _centerLatLng = const LatLng(-6.2088, 106.8456); // Default: Jakarta
  String _currentAddress = 'Memuat lokasi...';
  bool _isLoadingAddress = false;
  
  // Form state
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  bool _isConfirming = false;

  final Color _primaryDark = const Color(0xFF0B214D);
  final Color _bgGray = const Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _initializeLocation() async {
    final position = await LocationService.getDeviceLocation();
    
    if (position != null) {
      final latLng = LatLng(position.latitude, position.longitude);
      setState(() {
        _centerLatLng = latLng;
      });
      
      _mapController.animateCamera(
        CameraUpdate.newLatLng(latLng),
      );
      
      await _updateAddressFromCoordinates(latLng.latitude, latLng.longitude);
    } else {
      await _updateAddressFromCoordinates(_centerLatLng.latitude, _centerLatLng.longitude);
    }
  }

  Future<void> _updateAddressFromCoordinates(double latitude, double longitude) async {
    setState(() {
      _isLoadingAddress = true;
    });

    try {
      final address = await LocationService.reverseGeocode(latitude, longitude);
      
      if (mounted) {
        setState(() {
          _currentAddress = address;
          _addressController.text = address;
          _isLoadingAddress = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingAddress = false;
        });
      }
    }
  }

  void _onCameraMove(CameraPosition position) {
    setState(() {
      _centerLatLng = position.target;
    });
  }

  Future<void> _onCameraIdle() async {
    await _updateAddressFromCoordinates(_centerLatLng.latitude, _centerLatLng.longitude);
  }

  Future<void> _handleUseCurrentLocation() async {
    final position = await LocationService.getDeviceLocation();
    
    if (position != null) {
      final latLng = LatLng(position.latitude, position.longitude);
      
      _mapController.animateCamera(
        CameraUpdate.newLatLngZoom(latLng, 17),
      );
      
      await _updateAddressFromCoordinates(latLng.latitude, latLng.longitude);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat mengakses lokasi perangkat')),
        );
      }
    }
  }

  Future<void> _handleConfirmLocation() async {
    if (_addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat tidak boleh kosong')),
      );
      return;
    }

    setState(() {
      _isConfirming = true;
    });

    try {
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      orderProvider.setLocation(
        _centerLatLng.latitude,
        _centerLatLng.longitude,
        _addressController.text,
      );

      if (_notesController.text.isNotEmpty) {
        orderProvider.setNotes(_notesController.text);
      }

      if (mounted) {
        setState(() {
          _isConfirming = false;
        });
        Navigator.pushNamed(context, '/schedule');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isConfirming = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgGray,
      body: Stack(
        children: [
          // 1. Map Layer
          Positioned.fill(
            child: GoogleMap(
              onMapCreated: (controller) {
                _mapController = controller;
                _initializeLocation();
              },
              initialCameraPosition: CameraPosition(
                target: _centerLatLng,
                zoom: 15,
              ),
              onCameraMove: _onCameraMove,
              onCameraIdle: _onCameraIdle,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
            ),
          ),

          // 2. Center Pin Layer
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _primaryDark,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Pilih lokasi ini',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Icon(
                      Icons.location_on,
                      size: 40,
                      color: _primaryDark,
                    ),
                    // Add some offset so the pin tip points exactly to the center
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),

          // 3. Header & Stepper Layer
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.95),
                    Colors.white.withOpacity(0.8),
                    Colors.white.withOpacity(0),
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconButton(
                            icon: Icon(Icons.arrow_back, color: _primaryDark),
                            onPressed: () => Navigator.pop(context),
                          ),
                          Expanded(
                            child: Text(
                              'Book\nService',
                              style: TextStyle(
                                color: _primaryDark,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                height: 1.1,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.more_vert, color: _primaryDark),
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),
                    const OrderStepper(currentStep: 0),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),

          // My Location FAB
          Positioned(
            right: 16,
            bottom: MediaQuery.of(context).size.height * 0.4,
            child: FloatingActionButton(
              onPressed: _handleUseCurrentLocation,
              backgroundColor: Colors.white,
              child: Icon(Icons.my_location, color: _primaryDark),
            ),
          ),

          // 4. Draggable Bottom Sheet Layer
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2)),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Konfirmasi Lokasi',
                        style: TextStyle(
                          color: _primaryDark,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Address Field
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.location_on, color: _primaryDark),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _addressController,
                                maxLines: 2,
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: 'Alamat akan dimuat...',
                                  suffixIcon: _isLoadingAddress
                                      ? const Padding(
                                          padding: EdgeInsets.all(12),
                                          child: SizedBox(
                                            width: 16, height: 16,
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          ),
                                        )
                                      : null,
                                ),
                                style: TextStyle(color: _primaryDark, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Notes Field
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.edit_note, color: Colors.grey[600]),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _notesController,
                                maxLines: 1,
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  hintText: 'Catatan lokasi (Contoh: Pagar hijau...)',
                                  hintStyle: TextStyle(fontSize: 14),
                                ),
                                style: TextStyle(color: _primaryDark, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Confirm Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isConfirming ? null : _handleConfirmLocation,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryDark,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isConfirming
                              ? const SizedBox(
                                  width: 24, height: 24,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Text(
                                  'Konfirmasi Lokasi',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
