import 'package:flutter/material.dart';

class OrderStepper extends StatelessWidget {
  final int currentStep;
  final List<String> steps;
  final VoidCallback? onStepTapped;

  const OrderStepper({
    super.key,
    required this.currentStep,
    this.steps = const [
      'Lokasi',
      'Jadwal',
      'Konfirmasi',
    ],
    this.onStepTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          steps.length,
          (index) => Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Step indicator
                GestureDetector(
                  onTap: index < currentStep ? onStepTapped : null,
                  child: _buildStepCircle(context, index),
                ),
                // Connector line
                if (index < steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 2,
                      color: index < currentStep
                          ? const Color(0xFFE2E8F0) // Line color doesn't need to be blue if we follow design, it's just cyan/grey
                          : const Color(0xFFE2E8F0),
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepCircle(BuildContext context, int index) {
    final isCompleted = index < currentStep;
    final isCurrent = index == currentStep;
    
    final Color primaryDark = const Color(0xFF0B214D);
    final Color bgCyan = const Color(0xFFD0F0F2); // very light cyan for inactive

    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (isCompleted || isCurrent) ? primaryDark : bgCyan,
          ),
          child: Center(
            child: isCompleted
                ? const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 20,
                  )
                : Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isCurrent ? Colors.white : primaryDark.withOpacity(0.5),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          steps[index],
          style: TextStyle(
            color: primaryDark,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
