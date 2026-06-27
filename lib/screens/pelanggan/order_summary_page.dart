import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../services/order_service.dart';
import 'widgets/order_stepper.dart';

class OrderSummaryPage extends StatefulWidget {
  const OrderSummaryPage({super.key});

  @override
  State<OrderSummaryPage> createState() => _OrderSummaryPageState();
}

class _OrderSummaryPageState extends State<OrderSummaryPage> {
  bool _isCreatingOrder = false;
  final TextEditingController _notesController = TextEditingController();

  final Color _primaryDark = const Color(0xFF0B214D);
  final Color _bgGray = const Color(0xFFF8FAFC);
  final Color _textDark = const Color(0xFF1E293B);

  @override
  void initState() {
    super.initState();
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    _notesController.text = orderProvider.notes ?? '';
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleCreateOrder() async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    orderProvider.setNotes(_notesController.text.isEmpty ? null : _notesController.text);

    if (!orderProvider.isOrderValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data pesanan belum lengkap')),
      );
      return;
    }

    setState(() {
      _isCreatingOrder = true;
    });

    try {
      final orderRequest = orderProvider.buildOrderRequest();
      final result = await OrderService.createOrder(orderRequest);

      if (mounted) {
        setState(() {
          _isCreatingOrder = false;
        });

        if (result.success && result.orderResponse != null) {
          Navigator.pushNamed(
            context,
            '/payment',
            arguments: {
              'order_id': result.orderResponse!.orderId,
              'payment_url': result.orderResponse!.paymentUrl,
              'payment_instruction': result.orderResponse!.paymentInstruction,
            },
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${result.message}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCreatingOrder = false;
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
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: _primaryDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Order\nSummary',
          style: TextStyle(
            color: _primaryDark,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            height: 1.1,
          ),
          textAlign: TextAlign.left,
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert, color: _primaryDark),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, _) {
          return Column(
            children: [
              Container(
                color: Colors.white,
                child: const OrderStepper(currentStep: 2),
              ),
              
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order Details Card
                      _buildOrderDetailsCard(context, orderProvider),
                      const SizedBox(height: 16),

                      // Payment Method
                      _buildPaymentMethodSection(context, orderProvider),
                      const SizedBox(height: 16),

                      // Notes
                      _buildNotesSection(),
                      const SizedBox(height: 24),

                      // Price Summary
                      _buildPriceBreakdown(context, orderProvider),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              
              // Bottom Action Button
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(color: Colors.transparent),
                child: SafeArea(
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isCreatingOrder ? null : _handleCreateOrder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryDark,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: _isCreatingOrder
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(Colors.white),
                              ),
                            )
                          : const Text(
                              'Pesan Sekarang',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOrderDetailsCard(
    BuildContext context,
    OrderProvider orderProvider,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Details',
            style: TextStyle(
              color: _textDark,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Divider(color: Color(0xFFF1F5F9), thickness: 1),
          const SizedBox(height: 16),
          
          _buildDetailRow(
            icon: Icons.local_car_wash,
            label: 'Service',
            value: orderProvider.selectedPackage?.name ?? '-',
          ),
          const SizedBox(height: 20),
          
          _buildDetailRow(
            icon: Icons.directions_car,
            label: 'Vehicle',
            value: orderProvider.getVehicleTypeLabel(), // Just using type label as we don't have vehicle plate model in provider yet
          ),
          const SizedBox(height: 20),
          
          _buildDetailRow(
            icon: Icons.location_on,
            label: 'Location',
            value: orderProvider.address ?? '-',
          ),
          const SizedBox(height: 20),
          
          _buildDetailRow(
            icon: Icons.access_time,
            label: 'Schedule',
            value: orderProvider.isScheduled && orderProvider.scheduledAt != null
                ? _formatDateTime(orderProvider.scheduledAt!)
                : 'Hari ini, Segera',
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFE6F0FF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(icon, color: _primaryDark, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  color: _textDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodSection(
    BuildContext context,
    OrderProvider orderProvider,
  ) {
    final paymentMethods = [
      {'id': 'gopay', 'label': 'GoPay', 'icon': Icons.account_balance_wallet_outlined},
      {'id': 'ovo', 'label': 'OVO', 'icon': Icons.adjust},
      {'id': 'qris', 'label': 'QRIS', 'icon': Icons.qr_code_2},
      {'id': 'bank', 'label': 'Transfer', 'icon': Icons.account_balance},
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Method',
            style: TextStyle(
              color: _textDark,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFF1F5F9), thickness: 1),
          const SizedBox(height: 16),
          
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: paymentMethods.length,
            itemBuilder: (context, index) {
              final method = paymentMethods[index];
              final methodId = method['id'] as String;
              final isSelected = orderProvider.paymentMethod == methodId;

              return GestureDetector(
                onTap: () {
                  orderProvider.setPaymentMethod(methodId);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? _primaryDark : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        method['icon'] as IconData,
                        color: isSelected ? _primaryDark : Colors.grey[600],
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        method['label'] as String,
                        style: TextStyle(
                          color: isSelected ? _primaryDark : Colors.grey[800],
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Catatan tambahan (Opsional)',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _notesController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Contoh: Tolong bel di gerbang depan...',
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: _primaryDark),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceBreakdown(BuildContext context, OrderProvider orderProvider) {
    final subtotal = orderProvider.getSubtotal();
    final serviceFee = orderProvider.getServiceFee();
    final total = orderProvider.getTotal();

    return Column(
      children: [
        _buildPriceRow('Subtotal', subtotal),
        const SizedBox(height: 8),
        _buildPriceRow('Biaya Layanan', serviceFee),
        const SizedBox(height: 16),
        const Divider(color: Color(0xFFE2E8F0), thickness: 1),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Total',
              style: TextStyle(
                color: _textDark,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Rp\n${total.toStringAsFixed(0)}',
              style: TextStyle(
                color: _primaryDark,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.1,
              ),
              textAlign: TextAlign.right,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, double amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        Text(
          'Rp ${amount.toStringAsFixed(0)}',
          style: TextStyle(
            color: _textDark,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${dateTime.day} ${months[dateTime.month - 1]} ${dateTime.year}, '
        '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')} WIB';
  }
}
