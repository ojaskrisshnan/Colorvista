import 'package:flutter/material.dart';
import '../themes/theme.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _heightController = TextEditingController(text: '2.8');
  final _widthController = TextEditingController(text: '4.2');
  final _lengthController = TextEditingController(text: '5.5');
  
  int _coats = 2;
  bool _includeCeiling = false;
  double _pricePerGallon = 45.00;
  double _pricePerRoll = 35.00;

  // Outputs
  double _totalAreaSqft = 0.0;
  double _paintNeededGallons = 0.0;
  double _primerNeededGallons = 0.0;
  double _wallpaperRolls = 0.0;
  double _paintCost = 0.0;
  double _wallpaperCost = 0.0;
  double _laborCost = 0.0;

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  void _calculate() {
    final double h = double.tryParse(_heightController.text) ?? 2.8;
    final double w = double.tryParse(_widthController.text) ?? 4.2;
    final double l = double.tryParse(_lengthController.text) ?? 5.5;

    // Convert meters to feet: 1m = 3.28084 feet
    final double hFt = h * 3.28084;
    final double wFt = w * 3.28084;
    final double lFt = l * 3.28084;

    // Wall areas (4 walls): 2 * (w * h) + 2 * (l * h)
    double wallArea = 2 * (wFt * hFt) + 2 * (lFt * hFt);

    // Ceiling area (if included)
    if (_includeCeiling) {
      wallArea += (wFt * lFt);
    }

    // Subtract 10% for standard doors/windows cutouts
    wallArea = wallArea * 0.9;
    
    // Coverage constants:
    // 1 gallon of paint covers ~350 sqft (for 1 coat)
    // 1 gallon of primer covers ~200 sqft (for 1 coat)
    // 1 standard wallpaper roll covers ~53 sqft
    
    final paintGal = (wallArea / 350) * _coats;
    final primerGal = wallArea / 200;
    final wpRolls = wallArea / 53;

    setState(() {
      _totalAreaSqft = wallArea;
      _paintNeededGallons = paintGal;
      _primerNeededGallons = primerGal;
      _wallpaperRolls = wpRolls;
      
      _paintCost = paintGal * _pricePerGallon;
      _wallpaperCost = wpRolls * _pricePerRoll;
      
      // Estimated labor: $1.50 per sqft
      _laborCost = wallArea * 1.50;
    });
  }

  @override
  void dispose() {
    _heightController.dispose();
    _widthController.dispose();
    _lengthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paint & Wallpaper Calculator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Input Fields Card
            _buildInputCard(),
            const SizedBox(height: 20),

            // Calculation Results
            _buildResultsCard(),
            const SizedBox(height: 20),

            // Cost Estimates Table
            _buildCostCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return GlassContainer(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Room Dimensions (Meters)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _widthController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Width (m)', labelStyle: TextStyle(color: Colors.white70)),
                  onChanged: (v) => _calculate(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _lengthController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Length (m)', labelStyle: TextStyle(color: Colors.white70)),
                  onChanged: (v) => _calculate(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _heightController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Height (m)', labelStyle: TextStyle(color: Colors.white70)),
                  onChanged: (v) => _calculate(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Paint Coats:', style: TextStyle(color: Colors.white)),
              const SizedBox(width: 12),
              DropdownButton<int>(
                value: _coats,
                dropdownColor: const Color(0xFF15152D),
                style: const TextStyle(color: Colors.white),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('1 Coat')),
                  DropdownMenuItem(value: 2, child: Text('2 Coats')),
                  DropdownMenuItem(value: 3, child: Text('3 Coats')),
                ],
                onChanged: (val) {
                  setState(() => _coats = val ?? 2);
                  _calculate();
                },
              ),
              const Spacer(),
              const Text('Ceiling:', style: TextStyle(color: Colors.white)),
              Switch(
                value: _includeCeiling,
                activeColor: AppTheme.primaryGlow,
                onChanged: (val) {
                  setState(() => _includeCeiling = val);
                  _calculate();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Quantity Estimation', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
            const SizedBox(height: 16),
            _buildResultRow('Total Wall Area:', '${_totalAreaSqft.toStringAsFixed(0)} sqft'),
            _buildResultRow('Paint Needed:', '${_paintNeededGallons.toStringAsFixed(1)} Gallons'),
            _buildResultRow('Primer Needed:', '${_primerNeededGallons.toStringAsFixed(1)} Gallons'),
            _buildResultRow('Wallpaper Rolls:', '${_wallpaperRolls.toStringAsFixed(1)} Rolls'),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
        ],
      ),
    );
  }

  Widget _buildCostCard() {
    final double totalPaintJob = _paintCost + _laborCost;
    final double totalWpJob = _wallpaperCost + _laborCost;

    return GlassContainer(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cost Analysis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
          const SizedBox(height: 16),
          _buildResultRow('Estimated Labor Cost:', '\$${_laborCost.toStringAsFixed(2)}'),
          _buildResultRow('Estimated Paint Cost:', '\$${_paintCost.toStringAsFixed(2)}'),
          _buildResultRow('Estimated Wallpaper Cost:', '\$${_wallpaperCost.toStringAsFixed(2)}'),
          const Divider(color: Colors.white12, height: 20),
          _buildResultRow('Total (If Painting):', '\$${totalPaintJob.toStringAsFixed(2)}'),
          _buildResultRow('Total (If Wallpapering):', '\$${totalWpJob.toStringAsFixed(2)}'),
        ],
      ),
    );
  }
}
