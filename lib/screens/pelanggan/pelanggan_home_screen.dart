import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/banner.dart' as app_banner;
import '../../models/order.dart';
import '../../models/package.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../services/order_service.dart';
import 'widgets/empty_active_order.dart';
import 'order_history_page.dart';
import 'pelanggan_profile_page.dart';

class PelangganHomeScreen extends StatefulWidget {
  const PelangganHomeScreen({super.key});

  @override
  State<PelangganHomeScreen> createState() => _PelangganHomeScreenState();
}

class _PelangganHomeScreenState extends State<PelangganHomeScreen> {
  int _currentIndex = 0;
  int _bannerIndex = 0;

  // Data
  List<app_banner.Banner> _banners = [];
  List<Order> _activeOrders = [];
  List<Package> _popularPackages = [];

  // Loading states
  bool _loadingBanners = true;
  bool _loadingOrders = true;
  bool _loadingPackages = true;

  // Selected vehicle type
  String _selectedVehicle = 'mobil';
  final List<Map<String, String>> _vehicleTypes = [
    {'name': 'Mobil', 'icon': 'directions_car', 'value': 'mobil'},
    {'name': 'Motor', 'icon': 'two_wheeler', 'value': 'motor'},
  ];

  // Colors based on design
  final Color _primaryDark = const Color(0xFF0B214D);
  final Color _primaryCyan = const Color(0xFF5CE1E6);
  final Color _bgCyan = const Color(0xFFE6F7F9);
  final Color _bgGray = const Color(0xFFF8FAFC);
  final Color _textDark = const Color(0xFF1E293B);
  final Color _textGray = const Color(0xFF64748B);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([
      _loadBanners(),
      _loadActiveOrders(),
      _loadPopularPackages(),
    ]);
  }

  Future<void> _loadBanners() async {
    final result = await OrderService.getBanners();
    if (mounted) {
      setState(() {
        _banners = result.banners;
        _loadingBanners = false;
      });
    }
  }

  Future<void> _loadActiveOrders() async {
    final result = await OrderService.getActiveOrders();
    if (mounted) {
      setState(() {
        _activeOrders = result.orders;
        _loadingOrders = false;
      });
    }
  }

  Future<void> _loadPopularPackages() async {
    final result = await OrderService.getPopularPackages();
    if (mounted) {
      setState(() {
        _popularPackages = result.packages;
        _loadingPackages = false;
      });
    }
  }

  void _handleOrderNow() {
    Navigator.pushNamed(context, '/package-list');
  }

  void _handleTrackOrder(int orderId) {
    Navigator.pushNamed(
      context,
      '/order-tracking',
      arguments: orderId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final user = authProvider.user;
        final currencyFormat = NumberFormat.currency(
          locale: 'id_ID',
          symbol: 'Rp ',
          decimalDigits: 0,
        );

        return Scaffold(
          backgroundColor: _bgGray,
          body: IndexedStack(
            index: _currentIndex,
            children: [
              // Home Tab
              _buildHomeTab(user?.name, currencyFormat),
              // Orders Tab
              const OrderHistoryPage(),
              // History Tab
              const OrderHistoryPage(),
              // Profile Tab
              const PelangganProfilePage(),
            ],
          ),
          bottomNavigationBar: _buildBottomNavBar(),
        );
      },
    );
  }

  Widget _buildHomeTab(String? userName, NumberFormat currencyFormat) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // Custom App Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: _primaryDark,
                    backgroundImage: const NetworkImage(
                        'https://ui-avatars.com/api/?name=User&background=0D8ABC&color=fff'),
                    child: userName == null
                        ? const Icon(Icons.person, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo,',
                          style: TextStyle(color: _textGray, fontSize: 14),
                        ),
                        Text(
                          userName ?? 'User!',
                          style: TextStyle(
                            color: _primaryDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.notifications_none, color: _primaryDark),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),

          // Promo Banner Carousel
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: _buildBannerCarousel(),
            ),
          ),

          // Shortcut Buttons
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _buildPrimaryButton(
                      icon: Icons.directions_car,
                      label: 'Pesan\nSekarang',
                      onTap: _handleOrderNow,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSecondaryButton(
                      icon: Icons.calendar_today,
                      label: 'Jadwalkan',
                      onTap: () {
                        Navigator.pushNamed(context, '/package-list');
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.symmetric(vertical: 8)),

          // Vehicle Type Selection
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pilih Kendaraan',
                    style: TextStyle(
                      color: _textDark,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: _vehicleTypes.map((vehicle) {
                      final isSelected = _selectedVehicle == vehicle['value'];
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: vehicle == _vehicleTypes.first ? 6 : 0,
                            left: vehicle == _vehicleTypes.last ? 6 : 0,
                          ),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedVehicle = vehicle['value']!;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? _primaryCyan
                                      : Colors.grey[200]!,
                                  width: isSelected ? 2 : 1,
                                ),
                                boxShadow: [
                                  if (!isSelected)
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.02),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: _bgCyan,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      vehicle['icon'] == 'directions_car'
                                          ? Icons.directions_car
                                          : Icons.two_wheeler,
                                      color: _primaryDark,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    vehicle['name']!,
                                    style: TextStyle(
                                      color: _primaryDark,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.symmetric(vertical: 12)),

          // Active Orders Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Aktivitas Berjalan',
                style: TextStyle(
                  color: _textDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),

          if (_loadingOrders)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (_activeOrders.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: EmptyActiveOrder(onOrderNow: _handleOrderNow),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final order = _activeOrders[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: _buildActiveOrderCard(order),
                  );
                },
                childCount: _activeOrders.length,
              ),
            ),

          const SliverPadding(padding: EdgeInsets.symmetric(vertical: 12)),

          // Popular Packages Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Paket Populer',
                style: TextStyle(
                  color: _textDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),

          if (_loadingPackages)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (_popularPackages.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('Tidak ada paket populer')),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final package = _popularPackages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: _buildPackageListCard(package, currencyFormat),
                  );
                },
                childCount: _popularPackages.length,
              ),
            ),

          const SliverPadding(padding: EdgeInsets.symmetric(vertical: 24)),
        ],
      ),
    );
  }

  Widget _buildPrimaryButton(
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: _primaryDark,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: _primaryDark.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryButton(
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _primaryDark, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: _primaryDark, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: _primaryDark,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerCarousel() {
    if (_loadingBanners) {
      return const SizedBox(
        height: 160,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_banners.isEmpty) {
      return _buildDummyPromoCard();
    }

    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 160,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 5),
            enlargeCenterPage: true,
            viewportFraction: 0.85,
            onPageChanged: (index, reason) {
              setState(() => _bannerIndex = index);
            },
          ),
          items: _banners.map((banner) {
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: _primaryDark,
                boxShadow: [
                  BoxShadow(
                    color: _primaryDark.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: banner.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                          child: CircularProgressIndicator(color: Colors.white)),
                      errorWidget: (context, url, error) => _buildDummyPromoCard(),
                    ),
                    // Add gradient overlay to make text readable if API images don't have text
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _primaryDark.withOpacity(0.8),
                            Colors.transparent
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                    ),
                    // If we assume the banners from API might just be background images,
                    // we could add the dummy text here. But for now, let's keep the dummy
                    // as a fallback or assume the banner image contains the promotion info.
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: _banners.asMap().entries.map((entry) {
            return Container(
              width: _bannerIndex == entry.key ? 24 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: _bannerIndex == entry.key
                    ? _primaryCyan
                    : Colors.grey[300],
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDummyPromoCard() {
    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      height: 160,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _primaryDark,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primaryDark.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'PROMO SPESIAL',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Diskon 20% Cuci Pertama',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Maks. potongan Rp 25.000',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 12,
            ),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: _primaryDark,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              minimumSize: const Size(0, 32),
            ),
            child: const Text(
              'Klaim Sekarang',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveOrderCard(Order order) {
    double progress = 0.0;
    String statusText = '';
    Color badgeColor = _bgCyan;
    Color badgeTextColor = _primaryDark;

    switch (order.status) {
      case OrderStatus.pending:
        progress = 0.2;
        statusText = 'Menunggu konfirmasi';
        badgeColor = Colors.orange.withOpacity(0.1);
        badgeTextColor = Colors.orange;
        break;
      case OrderStatus.accepted:
        progress = 0.4;
        statusText = 'Washer bersiap';
        badgeColor = Colors.blue.withOpacity(0.1);
        badgeTextColor = Colors.blue;
        break;
      case OrderStatus.inProgress:
        progress = 0.7;
        statusText = 'Washer sedang menuju lokasi';
        badgeColor = _bgCyan;
        badgeTextColor = _primaryDark;
        break;
      case OrderStatus.completed:
        progress = 1.0;
        statusText = 'Pesanan selesai';
        badgeColor = Colors.green.withOpacity(0.1);
        badgeTextColor = Colors.green;
        break;
      default:
        progress = 0.0;
        statusText = 'Dibatalkan';
        badgeColor = Colors.red.withOpacity(0.1);
        badgeTextColor = Colors.red;
    }

    return GestureDetector(
      onTap: () => _handleTrackOrder(order.id),
      child: Container(
        padding: const EdgeInsets.all(16),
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
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _bgCyan,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.directions_car, color: _primaryDark, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pesanan #${order.id}',
                        style: TextStyle(
                          color: _textDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        order.customerLocation,
                        style: TextStyle(color: _textGray, fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getStatusLabel(order.status),
                    style: TextStyle(
                      color: badgeTextColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(_primaryCyan),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Spacer(),
                Text(
                  statusText,
                  style: const TextStyle(
                    color: Color(0xFF007A87),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPackageListCard(Package package, NumberFormat currencyFormat) {
    return Container(
      padding: const EdgeInsets.all(12),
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
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 80,
              height: 80,
              color: Colors.grey[100],
              child: package.imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: package.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                          child: CircularProgressIndicator(strokeWidth: 2)),
                      errorWidget: (context, url, error) => const Icon(
                          Icons.local_car_wash,
                          color: Colors.grey,
                          size: 32),
                    )
                  : const Icon(Icons.local_car_wash,
                      color: Colors.grey, size: 32),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.star, color: Color(0xFFFFB800), size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '4.9', // Dummy rating
                      style: TextStyle(
                        color: _primaryDark,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  package.name,
                  style: TextStyle(
                    color: _textDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  package.description,
                  style: TextStyle(color: _textGray, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  currencyFormat.format(package.price),
                  style: TextStyle(
                    color: _primaryDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: _primaryDark.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(Icons.arrow_forward, color: _primaryDark, size: 18),
              onPressed: () {
                final orderProvider =
                    Provider.of<OrderProvider>(context, listen: false);
                orderProvider.setSelectedPackageFromPackage(package);
                Navigator.pushNamed(
                  context,
                  '/package-detail',
                  arguments: package.id,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        labelTextStyle: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return TextStyle(
                color: _primaryDark, fontSize: 11, fontWeight: FontWeight.w600);
          }
          return const TextStyle(
              color: Colors.grey, fontSize: 11, fontWeight: FontWeight.w500);
        }),
      ),
      child: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        backgroundColor: Colors.white,
        indicatorColor: _primaryCyan.withOpacity(0.6),
        height: 65,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(Icons.shopping_bag),
            label: 'Pesan',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Menunggu';
      case OrderStatus.accepted:
        return 'Diterima';
      case OrderStatus.inProgress:
        return 'Menuju Lokasi';
      case OrderStatus.completed:
        return 'Selesai';
      case OrderStatus.rejected:
        return 'Ditolak';
      case OrderStatus.cancelled:
        return 'Dibatalkan';
    }
  }
}
