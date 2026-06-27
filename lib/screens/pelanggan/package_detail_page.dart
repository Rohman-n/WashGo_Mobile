import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../models/package.dart';
import '../../services/order_service.dart';

class PackageDetailPage extends StatefulWidget {
  final int packageId;

  const PackageDetailPage({
    super.key,
    required this.packageId,
  });

  @override
  State<PackageDetailPage> createState() => _PackageDetailPageState();
}

class _PackageDetailPageState extends State<PackageDetailPage> {
  Package? _package;
  bool _isLoading = true;
  String? _errorMessage;

  // Colors
  final Color _primaryDark = const Color(0xFF0B214D);
  final Color _bgGray = const Color(0xFFF8FAFC);
  final Color _textDark = const Color(0xFF1E293B);
  final Color _textGray = const Color(0xFF64748B);
  final Color _teal = const Color(0xFF007A87);

  @override
  void initState() {
    super.initState();
    _loadPackageDetail();
  }

  Future<void> _loadPackageDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await OrderService.getPackageDetail(widget.packageId);

      if (result.success && result.package != null) {
        setState(() {
          _package = result.package;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal memuat detail paket: $e';
        _isLoading = false;
      });
    }
  }

  void _handleContinue() {
    if (_package != null) {
      // Package already saved to OrderProvider in PackageListPage
      Navigator.pushNamed(context, '/location-picker');
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: _bgGray,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: _primaryDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'WashGo',
          style: TextStyle(
            color: _primaryDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_none, color: _primaryDark),
            onPressed: () {},
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_errorMessage!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadPackageDetail,
                        style: ElevatedButton.styleFrom(backgroundColor: _primaryDark),
                        child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                )
              : _package == null
                  ? const Center(child: Text('Paket tidak ditemukan'))
                  : Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Hero Image Section
                                _buildHeroSection(currencyFormat),

                                // Content Sections
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Description Card
                                      _buildDescriptionCard(),
                                      const SizedBox(height: 16),
                                      // Work Items Card
                                      _buildWorkItemsCard(),
                                      const SizedBox(height: 24),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Bottom Navigation Bar with Button
                        _buildBottomBar(),
                      ],
                    ),
    );
  }

  Widget _buildHeroSection(NumberFormat currencyFormat) {
    return Stack(
      children: [
        // Image
        SizedBox(
          height: 320,
          width: double.infinity,
          child: _package!.imageUrl != null
              ? CachedNetworkImage(
                  imageUrl: _package!.imageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[200],
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.local_car_wash, size: 64, color: Colors.grey),
                  ),
                )
              : Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.local_car_wash, size: 64, color: Colors.grey),
                ),
        ),
        
        // Gradient overlay to make text readable and blend with background
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 160,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  _bgGray,
                  _bgGray.withOpacity(0.9),
                  _bgGray.withOpacity(0.0),
                ],
              ),
            ),
          ),
        ),

        // Text Content
        Positioned(
          bottom: 16,
          left: 16,
          right: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Premium Badge
              if (_package!.isPopular || _package!.name.toLowerCase().contains('premium'))
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _primaryDark.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Premium Service',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              
              const SizedBox(height: 12),
              
              // Title
              Text(
                _package!.name,
                style: TextStyle(
                  color: _primaryDark,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Duration and Price
              Row(
                children: [
                  Icon(Icons.access_time, color: _primaryDark, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    _package!.formattedDuration,
                    style: TextStyle(
                      color: _textDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Icon(Icons.payments_outlined, color: _primaryDark, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    currencyFormat.format(_package!.price),
                    style: TextStyle(
                      color: _primaryDark,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Deskripsi Layanan',
            style: TextStyle(
              color: _textDark,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _package!.description,
            style: TextStyle(
              color: _textGray,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkItemsCard() {
    // Determine the items to show
    List<String> items = _package!.items;
    
    // If items is empty from API, provide some dummy data to match design
    if (items.isEmpty) {
      items = [
        'Cuci eksterior premium',
        'Wax proteksi cat',
        'Pembersihan ban & velg',
        'Vacum interior detail',
        'Pembersihan kaca',
      ];
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Apa yang dikerjakan?',
            style: TextStyle(
              color: _textDark,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle,
                  color: _teal,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      color: _textGray,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: _handleContinue,
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryDark,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text(
                'Lanjutkan ke Pemesanan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
