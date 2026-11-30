import 'dart:math';
import 'package:flutter/material.dart';
import 'constants.dart';
import 'widgets.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  double price = 300000;
  double down = 20;
  double rate = 5;
  double years = 20;

  double get loan => price * (1 - down / 100);
  double get monthly {
    final r = rate / 100 / 12;
    final n = years * 12;
    if (r == 0) return loan / n;
    return loan * r * pow(1 + r, n) / (pow(1 + r, n) - 1);
  }
  double get totalPayment => monthly * years * 12;
  double get totalInterest => totalPayment - loan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const PageHeader(title: 'Mortgage Calculator', showBack: false),
              const SizedBox(height: 24),
              
              // Result Card
              GlassCard(
                padding: const EdgeInsets.all(24),
                color: kTeal,
                borderColor: Colors.transparent,
                child: Column(
                  children: [
                    const Text('Monthly Payment', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.home_work, color: Colors.white, size: 28),
                        const SizedBox(width: 8),
                        Text('${monthly.toStringAsFixed(2)} TND', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Sliders
              _sliderCard('Property Price', '${price.toInt()} TND', price, 50000, 1000000, (v) => setState(() => price = v)),
              _sliderCard('Down Payment', '${down.toInt()}%', down, 0, 50, (v) => setState(() => down = v)),
              _sliderCard('Interest Rate', '${rate.toStringAsFixed(1)}%', rate, 1, 15, (v) => setState(() => rate = v)),
              _sliderCard('Duration', '${years.toInt()} years', years, 5, 30, (v) => setState(() => years = v)),
              
              const SizedBox(height: 24),

              // Summary Card
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _summaryRow('Principal', '${loan.toInt()} TND'),
                    const SizedBox(height: 12),
                    _summaryRow('Total Interest', '${totalInterest.toInt()} TND'),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(color: kGlassBorder, height: 1),
                    ),
                    _summaryRow('Total Payment', '${totalPayment.toInt()} TND', isBold: true),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('* This is an estimate.', style: TextStyle(color: kGrey, fontSize: 12)),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sliderCard(String label, String value, double v, double min, double max, ValueChanged<double> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: kGlassWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kGlassBorder),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: kNavy, fontWeight: FontWeight.w600, fontSize: 14)),
              Text(value, style: const TextStyle(color: kNavy, fontWeight: FontWeight.w800, fontSize: 14)),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: kTeal,
              inactiveTrackColor: kTealLight,
              thumbColor: Colors.white,
              overlayColor: kTeal.withValues(alpha: 0.1),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
              trackHeight: 4,
            ),
            child: Slider(value: v, min: min, max: max, onChanged: onChanged),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: isBold ? kNavy : kGrey, fontWeight: isBold ? FontWeight.w700 : FontWeight.w500, fontSize: 14)),
        Text(value, style: TextStyle(color: isBold ? kTeal : kNavy, fontWeight: isBold ? FontWeight.w800 : FontWeight.w600, fontSize: 14)),
      ],
    );
  }
}