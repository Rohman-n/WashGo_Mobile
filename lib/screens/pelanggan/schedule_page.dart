import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/schedule_order_model.dart';
import '../../providers/order_provider.dart';
import '../../services/schedule_service.dart';
import 'widgets/order_stepper.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  bool _isScheduled = false; // false = Sekarang, true = Jadwalkan
  DateTime? _selectedDate;
  TimeSlot? _selectedSlot;
  bool _isLoadingSlots = false;
  List<TimeSlot> _availableSlots = [];
  String? _errorMessage;

  final Color _primaryDark = const Color(0xFF0B214D);
  final Color _bgGray = const Color(0xFFF8FAFC);
  final Color _textDark = const Color(0xFF1E293B);

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  Future<void> _loadTimeSlots(DateTime date) async {
    setState(() {
      _isLoadingSlots = true;
      _errorMessage = null;
    });

    final result = await ScheduleService.getAvailableSlots(date);
    
    setState(() {
      _isLoadingSlots = false;
      if (result.success) {
        _availableSlots = result.slots;
        _selectedSlot = null;
      } else {
        _errorMessage = result.message;
        _availableSlots = [];
      }
    });
  }

  void _handleScheduleToggle(bool scheduled) {
    setState(() {
      _isScheduled = scheduled;
      if (!scheduled) {
        _selectedDate = null;
        _selectedSlot = null;
      } else {
        _selectedDate = DateTime.now();
        _loadTimeSlots(DateTime.now());
      }
    });
  }

  void _handleContinue() {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    
    if (_isScheduled) {
      if (_selectedDate == null || _selectedSlot == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pilih tanggal dan waktu terlebih dahulu')),
        );
        return;
      }

      final timeComponents = _selectedSlot!.time.split('-')[0].trim().split(':');
      final hour = int.parse(timeComponents[0]);
      final minute = int.parse(timeComponents[1]);
      
      final scheduledDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        hour,
        minute,
      );

      orderProvider.setScheduledTime(scheduledDateTime);
      orderProvider.setIsScheduled(true);
    } else {
      orderProvider.setIsScheduled(false);
      orderProvider.setScheduledTime(null);
    }

    Navigator.of(context).pushNamed('/order-summary');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgGray,
      appBar: AppBar(
        backgroundColor: _bgGray,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: _primaryDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Book\nService',
          style: TextStyle(
            color: _primaryDark,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            height: 1.1,
          ),
          textAlign: TextAlign.center,
        ),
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
              const OrderStepper(currentStep: 1),
              
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kapan kami bisa datang?',
                        style: TextStyle(
                          color: _primaryDark,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pilih waktu terbaik untuk layanan kendaraan Anda.',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Custom Toggle
                      Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9), // Light grayish blue
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _handleScheduleToggle(false),
                                child: Container(
                                  margin: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: !_isScheduled ? Colors.white : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: !_isScheduled
                                        ? [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.05),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Sekarang',
                                      style: TextStyle(
                                        color: _primaryDark,
                                        fontWeight: !_isScheduled ? FontWeight.bold : FontWeight.w500,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _handleScheduleToggle(true),
                                child: Container(
                                  margin: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: _isScheduled ? Colors.white : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: _isScheduled
                                        ? [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.05),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Jadwalkan',
                                      style: TextStyle(
                                        color: _primaryDark,
                                        fontWeight: _isScheduled ? FontWeight.bold : FontWeight.w500,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),

                      if (_isScheduled) ...[
                        _buildScheduleOption(),
                      ] else ...[
                         // The rest of the page can be empty when "Sekarang" is selected
                         // just some spacing
                         const SizedBox(height: 40),
                      ],
                    ],
                  ),
                ),
              ),
              
              // Bottom Section (Info Box & Button)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _bgGray,
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      // Info Box
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F0FF), // Light blue tint
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: _primaryDark),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                !_isScheduled 
                                  ? 'Petugas akan segera tiba ke lokasi Anda.'
                                  : 'Petugas akan tiba tepat waktu pada tanggal dan jam yang dipilih.',
                                style: TextStyle(
                                  color: _textDark,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Continue Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _handleContinue,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryDark,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Text(
                                'Lanjut ke Pembayaran',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildScheduleOption() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pilih Tanggal',
          style: TextStyle(
            color: _primaryDark,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        _buildDateSelector(),
        const SizedBox(height: 24),

        Text(
          'Pilih Waktu',
          style: TextStyle(
            color: _primaryDark,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        _buildTimeSlotGrid(),
      ],
    );
  }

  Widget _buildDateSelector() {
    final availableDates = ScheduleService.getAvailableDates();

    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: availableDates.length,
        itemBuilder: (context, index) {
          final date = availableDates[index];
          final isSelected = _selectedDate != null &&
              _selectedDate!.year == date.year &&
              _selectedDate!.month == date.month &&
              _selectedDate!.day == date.day;

          return Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedDate = date;
                });
                _loadTimeSlots(date);
              },
              child: Container(
                width: 70,
                decoration: BoxDecoration(
                  color: isSelected ? _primaryDark : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? _primaryDark : Colors.grey[300]!,
                  ),
                  boxShadow: !isSelected ? [
                    BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))
                  ] : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _getDayName(date.weekday),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${date.day}/${date.month}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : _primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeSlotGrid() {
    if (_isLoadingSlots) {
      return Container(
        height: 150,
        alignment: Alignment.center,
        child: CircularProgressIndicator(color: _primaryDark),
      );
    }

    if (_errorMessage != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (_availableSlots.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.amber.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(Icons.info_outline, color: Colors.amber[700]),
            const SizedBox(height: 8),
            Text(
              'Tidak ada slot waktu tersedia untuk tanggal ini',
              style: TextStyle(color: Colors.amber[700]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.5,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _availableSlots.length,
      itemBuilder: (context, index) {
        final slot = _availableSlots[index];
        final isSelected = _selectedSlot?.id == slot.id;

        return GestureDetector(
          onTap: slot.available
              ? () {
                  setState(() {
                    _selectedSlot = slot;
                  });
                }
              : null,
          child: Container(
            decoration: BoxDecoration(
              color: !slot.available
                  ? Colors.grey[100]
                  : isSelected
                      ? _primaryDark
                      : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: !slot.available
                    ? Colors.grey[200]!
                    : isSelected
                        ? _primaryDark
                        : Colors.grey[300]!,
              ),
              boxShadow: (slot.available && !isSelected) ? [
                 BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))
              ] : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  slot.time,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: !slot.available
                        ? Colors.grey[400]
                        : isSelected
                            ? Colors.white
                            : _primaryDark,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (!slot.available)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      'Penuh',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getDayName(int weekday) {
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return days[weekday - 1];
  }
}
