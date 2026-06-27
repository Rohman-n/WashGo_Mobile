import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/package.dart';
import '../../providers/order_provider.dart';
import '../../services/order_service.dart';

class PackageListPage extends StatefulWidget {
  const PackageListPage({super.key});

  @override
  State<PackageListPage> createState() => _PackageListPageState();
}

class _PackageListPageState extends State<PackageListPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late Map<String, List<Package>> _packagesByType;
  bool _isLoading = true;
  String? _errorMessage;

  final List<String> _vehicleTypes = ['Semua', 'Mobil', 'Motor', 'Lainnya'];
  final List<String> _vehicleTypeValues = ['all', 'mobil', 'motor', 'truck'];

  // Selected package tracking (local to this screen)
  int? _selectedPackageId;

  // Colors
  final Color _primaryDark = const Color(0xFF0B214D);
  final Color _bgCyan = const Color(0xFFE6F7F9);
  final Color _bgGray = const Color(0xFFF8FAFC);
  final Color _textDark = const Color(0xFF1E293B);
  final Color _primaryCyan = const Color(0xFF5CE1E6);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _vehicleTypes.length, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    _packagesByType = {};
    _loadPackages();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPackages() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Load packages for each vehicle type
      for (int i = 0; i < _vehicleTypeValues.length; i++) {
        final result = await OrderService.getPackages(
          vehicleType: _vehicleTypeValues[i],
        );

        if (result.success) {
          _packagesByType[_vehicleTypeValues[i]] = result.packages;
        } else {
          setState(() {
            _errorMessage = result.message;
          });
        }
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Gagal memuat paket: $e';
        });
      }
    }
  }

  void _handlePackageSelected(Package package) {
    setState(() {
      _selectedPackageId = package.id;
    });
    
    // Save to OrderProvider
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    orderProvider.setSelectedPackageFromPackage(package);

    // Give a slight delay for user to see the selection before navigating
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        Navigator.pushNamed(
          context,
          '/package-detail',
          arguments: package.id,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgGray,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Custom Header
            Padding(
              padding: const EdgeInsets.only(top: 16, left: 8, right: 16, bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: _primaryDark),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pilih\nLayanan',
                      style: TextStyle(
                        color: _primaryDark,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Custom Tabs (Pills)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _vehicleTypes.length,
                  itemBuilder: (context, index) {
                    final isSelected = _tabController.index == index;
                    return GestureDetector(
                      onTap: () {
                        _tabController.animateTo(index);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? _primaryDark : _bgCyan,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Text(
                            _vehicleTypes[index],
                            style: TextStyle(
                              color: isSelected ? Colors.white : _textDark.withOpacity(0.7),
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            
            const SizedBox(height: 16),

            // Content Area
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(_errorMessage!),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _loadPackages,
                                child: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        )
                      : TabBarView(
                          controller: _tabController,
                          children: _vehicleTypeValues.map((vehicleType) {
                            final packages = _packagesByType[vehicleType] ?? [];

                            if (packages.isEmpty) {
                              return const Center(
                                child: Text('Tidak ada layanan untuk kategori ini'),
                              );
                            }

                            return ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                              itemCount: packages.length,
                              itemBuilder: (context, index) {
                                final pkg = packages[index];
                                final isSelected = pkg.id == _selectedPackageId;
                                return _PackageCard(
                                  package: pkg,
                                  isSelected: isSelected,
                                  onSelect: () => _handlePackageSelected(pkg),
                                );
                              },
                            );
                          }).toList(),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  final Package package;
  final bool isSelected;
  final VoidCallback onSelect;

  const _PackageCard({
    required this.package,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final Color primaryDark = const Color(0xFF0B214D);
    final Color bgCyan = const Color(0xFFE6F7F9);
    final Color primaryCyan = const Color(0xFF5CE1E6);
    final Color textGray = const Color(0xFF64748B);

    // Determine icon based on name (dummy logic to match design)
    IconData getIcon() {
      final name = package.name.toLowerCase();
      if (name.contains('wax')) return Icons.auto_awesome;
      if (name.contains('kaca')) return Icons.cleaning_services;
      return Icons.directions_car;
    }

    return GestureDetector(
      onTap: onSelect,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primaryCyan : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Icon Container
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: bgCyan,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      getIcon(),
                      color: primaryDark,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title and Price
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                package.name,
                                style: TextStyle(
                                  color: primaryDark,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              currencyFormat.format(package.price),
                              style: TextStyle(
                                color: primaryDark,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        
                        // Description
                        Text(
                          package.description,
                          style: TextStyle(
                            color: textGray,
                            fontSize: 12,
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // Duration and Radio Button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.access_time, color: textGray, size: 14),
                                const SizedBox(width: 4),
                                Text(
                                  package.formattedDuration,
                                  style: TextStyle(
                                    color: textGray,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            
                            // Radio indicator
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? primaryCyan : Colors.grey[300]!,
                                  width: 2,
                                ),
                              ),
                              child: isSelected
                                  ? Center(
                                      child: Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: primaryCyan,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Popular Badge
            if (package.isPopular)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: primaryCyan,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(14),
                      bottomLeft: Radius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'TERLARIS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
