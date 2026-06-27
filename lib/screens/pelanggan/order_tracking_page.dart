import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../models/order.dart';
import '../../providers/order_tracking_provider.dart';
import 'widgets/order_status_stepper.dart';
import 'widgets/worker_info_panel.dart';

class OrderTrackingPage extends StatefulWidget {
  final int orderId;
  final bool useFirebase;

  const OrderTrackingPage({
    super.key,
    required this.orderId,
    this.useFirebase = true,
  });

  @override
  State<OrderTrackingPage> createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends State<OrderTrackingPage> {
  late OrderTrackingProvider _provider;
  GoogleMapController? _mapController;
  late LatLng _customerLocation;
  late LatLng _initialMapCenter;

  @override
  void initState() {
    super.initState();
    _provider = Provider.of<OrderTrackingProvider>(context, listen: false);
    _initializeTracking();
  }

  Future<void> _initializeTracking() async {
    await _provider.initializeTracking(
      widget.orderId,
      useFirebase: widget.useFirebase,
    );

    // Set initial map location
    if (_provider.currentOrder != null) {
      final lat = _provider.currentOrder!.latitude ?? -6.2088;
      final lng = _provider.currentOrder!.longitude ?? 106.8456;
      _customerLocation = LatLng(lat, lng);
      _initialMapCenter = _customerLocation;
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tracking Pesanan'),
        elevation: 0,
        actions: [
          if (_provider.currentOrder?.status == OrderStatus.accepted)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Center(
                child: Chip(
                  label: Text(
                    'Status: ${_getStatusLabel(_provider.currentOrder!.status)}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: _getStatusColor(_provider.currentOrder!.status),
                ),
              ),
            ),
        ],
      ),
      body: Consumer<OrderTrackingProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.currentOrder == null) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.currentOrder == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(provider.errorMessage),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      _initializeTracking();
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final order = provider.currentOrder!;
          final timeEstimate = provider.getTimeEstimate();

          return DraggableScrollableSheet(
            initialChildSize: 0.35,
            minChildSize: 0.35,
            maxChildSize: 0.8,
            builder: (context, scrollController) {
              return Stack(
                children: [
                  // Google Map
                  GoogleMap(
                    onMapCreated: (controller) {
                      _mapController = controller;
                      _animateToLocation(_customerLocation);
                    },
                    initialCameraPosition: CameraPosition(
                      target: _initialMapCenter,
                      zoom: 15,
                    ),
                    markers: _buildMarkers(provider),
                    polylines: _buildPolylines(provider),
                    myLocationButtonEnabled: true,
                    myLocationEnabled: true,
                  ),
                  // Bottom draggable sheet
                  DraggableScrollableSheet(
                    initialChildSize: 0.35,
                    minChildSize: 0.35,
                    maxChildSize: 0.8,
                    expand: false,
                    builder: (context, scrollController) {
                      return SingleChildScrollView(
                        controller: scrollController,
                        child: Column(
                          children: [
                            // Drag handle
                            Center(
                              child: Container(
                                width: 40,
                                height: 4,
                                margin: const EdgeInsets.only(top: 8, bottom: 8),
                                decoration: BoxDecoration(
                                  color: Colors.grey[400],
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            // Worker info panel
                            WorkerInfoPanel(
                              order: order,
                              workerLocation: provider.workerLocation,
                              timeEstimate: timeEstimate,
                            ),
                            const SizedBox(height: 16),
                            // Status stepper
                            OrderStatusStepper(
                              currentStatus: order.status,
                              statusTimestamps: provider.statusTimestamps,
                            ),
                            const SizedBox(height: 16),
                            // Cancel order button (only if status is accepted)
                            if (order.status == OrderStatus.accepted)
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    icon: const Icon(Icons.cancel_outlined),
                                    label: const Text('Batalkan Pesanan'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                    ),
                                    onPressed: () {
                                      _showCancelConfirmation(context, provider, order.id);
                                    },
                                  ),
                                ),
                              ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Set<Marker> _buildMarkers(OrderTrackingProvider provider) {
    final markers = <Marker>{};

    // Customer location marker (blue pin)
    if (_provider.currentOrder?.latitude != null &&
        _provider.currentOrder?.longitude != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('customer'),
          position: _customerLocation,
          infoWindow: InfoWindow(
            title: 'Lokasi Anda',
            snippet: _provider.currentOrder!.customerLocation,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueBlue,
          ),
        ),
      );
    }

    // Worker location marker (custom avatar)
    if (provider.workerLocation != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('worker'),
          position: LatLng(
            provider.workerLocation!.latitude,
            provider.workerLocation!.longitude,
          ),
          infoWindow: InfoWindow(
            title: provider.workerLocation!.workerName ?? 'Pekerja',
            snippet: 'Rating: ${provider.workerLocation!.rating?.toStringAsFixed(1) ?? '0.0'}',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
        ),
      );
    }

    return markers;
  }

  Set<Polyline> _buildPolylines(OrderTrackingProvider provider) {
    final polylines = <Polyline>{};

    // Draw line from customer to worker if available
    if (provider.workerLocation != null &&
        _provider.currentOrder?.latitude != null) {
      polylines.add(
        Polyline(
          polylineId: const PolylineId('route'),
          points: [
            _customerLocation,
            LatLng(
              provider.workerLocation!.latitude,
              provider.workerLocation!.longitude,
            ),
          ],
          color: Theme.of(context).primaryColor,
          width: 4,
          geodesic: true,
        ),
      );
    }

    return polylines;
  }

  void _animateToLocation(LatLng location) {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: location,
          zoom: 15,
        ),
      ),
    );
  }

  String _getStatusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Menunggu Konfirmasi';
      case OrderStatus.accepted:
        return 'Dikonfirmasi';
      case OrderStatus.inProgress:
        return 'Dalam Proses';
      case OrderStatus.completed:
        return 'Selesai';
      case OrderStatus.rejected:
        return 'Ditolak';
      case OrderStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.grey;
      case OrderStatus.accepted:
        return Colors.blue;
      case OrderStatus.inProgress:
        return Colors.orange;
      case OrderStatus.completed:
        return Colors.green;
      case OrderStatus.rejected:
        return Colors.red;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }

  void _showCancelConfirmation(
    BuildContext context,
    OrderTrackingProvider provider,
    int orderId,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan Pesanan'),
        content: const Text(
          'Apakah Anda yakin ingin membatalkan pesanan ini? '
          'Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tidak'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              _performCancelOrder(provider, orderId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );
  }

  Future<void> _performCancelOrder(
    OrderTrackingProvider provider,
    int orderId,
  ) async {
    final success = await provider.cancelOrder(orderId);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pesanan berhasil dibatalkan'),
            backgroundColor: Colors.green,
          ),
        );
        // Navigate back after 1 second
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            Navigator.pop(context);
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membatalkan pesanan: ${provider.errorMessage}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
