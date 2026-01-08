import 'package:flutter/material.dart';

void main() {
  runApp(const MeasuresConverterApp());
}

class MeasuresConverterApp extends StatelessWidget {
  const MeasuresConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Measures Converter',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const ConverterHomePage(),
    );
  }
}

class ConverterHomePage extends StatefulWidget {
  const ConverterHomePage({super.key});

  @override
  State<ConverterHomePage> createState() => _ConverterHomePageState();
}

class _ConverterHomePageState extends State<ConverterHomePage> {
  String _category = 'Length';
  String _fromUnit = 'meters';
  String _toUnit = 'feet';

  final TextEditingController _controller = TextEditingController(text: '100');

  String _result = '100.0 meters are 328.084 feet';
  final List<String> _history = [];

  // Corrected structure: 'units' is List<String>, 'toBase' is Map<String, double>?
  final Map<String, Map<String, dynamic>> _unitsByCategory = {
    'Length': {
      'units': [
        'meters',
        'feet',
        'kilometers',
        'miles',
        'centimeters',
        'inches',
      ],
      'toBase': {
        // to meters
        'meters': 1.0,
        'feet': 0.3048,
        'kilometers': 1000.0,
        'miles': 1609.344,
        'centimeters': 0.01,
        'inches': 0.0254,
      },
    },
    'Weight': {
      'units': ['kilograms', 'pounds', 'grams', 'ounces'],
      'toBase': {
        // to kilograms
        'kilograms': 1.0,
        'pounds': 0.45359237,
        'grams': 0.001,
        'ounces': 0.0283495231,
      },
    },
    'Temperature': {
      'units': ['Celsius', 'Fahrenheit', 'Kelvin'],
      'toBase': null, // No base conversion needed for temperature
    },
  };

  @override
  void initState() {
    super.initState();
    _controller.addListener(_performConversion);
    _performConversion();
  }

  void _performConversion() {
    final String input = _controller.text.trim();
    final double? value = double.tryParse(input);

    if (input.isEmpty || value == null || value < 0) {
      setState(() => _result = 'Enter a valid positive number');
      return;
    }

    final List<String> currentUnits =
        _unitsByCategory[_category]!['units'] as List<String>;

    if (!currentUnits.contains(_fromUnit) || !currentUnits.contains(_toUnit)) {
      return;
    }

    double converted;

    if (_category == 'Temperature') {
      double celsius = value;
      if (_fromUnit == 'Fahrenheit') {
        celsius = (value - 32) * 5 / 9;
      } else if (_fromUnit == 'Kelvin') {
        celsius = value - 273.15;
      }

      if (_toUnit == 'Fahrenheit') {
        converted = celsius * 9 / 5 + 32;
      } else if (_toUnit == 'Kelvin') {
        converted = celsius + 273.15;
      } else {
        converted = celsius; // to Celsius
      }
    } else {
      final Map<String, double>? factors =
          _unitsByCategory[_category]!['toBase'] as Map<String, double>?;
      if (factors == null) {
        setState(() => _result = 'Conversion not supported');
        return;
      }
      final double inBase = value * factors[_fromUnit]!;
      converted = inBase / factors[_toUnit]!;
    }

    final String formatted = converted
        .toStringAsFixed(4)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');

    final String newResult = '$value $_fromUnit are $formatted $_toUnit';

    setState(() {
      _result = newResult;
      _history.insert(0, newResult);
      if (_history.length > 5) _history.removeLast();
    });
  }

  void _updateCategory(String newCategory) {
    setState(() {
      _category = newCategory;
      final List<String> units =
          _unitsByCategory[newCategory]!['units'] as List<String>;
      _fromUnit = units[0];
      _toUnit = units[1];
    });
    _performConversion();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> units =
        _unitsByCategory[_category]!['units'] as List<String>;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Measures Converter'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Length', label: Text('Length')),
                ButtonSegment(value: 'Weight', label: Text('Weight')),
                ButtonSegment(value: 'Temperature', label: Text('Temperature')),
              ],
              selected: {_category},
              onSelectionChanged: (Set<String> newSelection) {
                _updateCategory(newSelection.first);
              },
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: 'Enter value',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 40),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'From',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...units.map(
                        (unit) => RadioListTile<String>(
                          title: Text(unit),
                          value: unit,
                          groupValue: _fromUnit,
                          onChanged: (val) {
                            setState(() => _fromUnit = val!);
                            _performConversion();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'To',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...units.map(
                        (unit) => RadioListTile<String>(
                          title: Text(unit),
                          value: unit,
                          groupValue: _toUnit,
                          onChanged: (val) {
                            setState(() => _toUnit = val!);
                            _performConversion();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Text(
              _result,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            const Divider(),
            const Text(
              'Recent Conversions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ..._history.map(
              (entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Text('• $entry', style: const TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
