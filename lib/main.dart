import 'package:flutter/material.dart';

// Program entry point. Flutter starts running the app from here.
void main() {
  runApp(const MeasuresConverterApp());
}

// Main application widget. It sets the title, theme, and first screen.
class MeasuresConverterApp extends StatelessWidget {
  const MeasuresConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Measures Converter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2196F3)),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          floatingLabelBehavior: FloatingLabelBehavior.never,
        ),
      ),
      home: const MeasuresConverterPage(),
    );
  }
}

// This screen is stateful because the selected units, typed value,
// validation message, and conversion result can change while the app is open.
class MeasuresConverterPage extends StatefulWidget {
  const MeasuresConverterPage({super.key});

  @override
  State<MeasuresConverterPage> createState() => _MeasuresConverterPageState();
}

class _MeasuresConverterPageState extends State<MeasuresConverterPage> {
  // The controller lets the program read and update the number typed by the user.
  final TextEditingController _valueController =
      TextEditingController(text: '100');

  // Default values match the assignment example in the screenshot.
  UnitDefinition _fromUnit = findUnit('meters');
  UnitDefinition _toUnit = findUnit('feet');
  ConversionResult? _result =
      convertMeasurement(100, findUnit('meters'), findUnit('feet'));
  String? _inputError;

  // Only show target units from the same category. For example, distance units
  // can convert to other distance units, but not to weight units.
  List<UnitDefinition> get _compatibleToUnits => units
      .where((UnitDefinition unit) => unit.category == _fromUnit.category)
      .toList(growable: false);

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Measures Converter'),
        centerTitle: true,
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Value input section.
                  const _SectionLabel('Value'),
                  TextField(
                    controller: _valueController,
                    decoration: InputDecoration(
                      errorText: _inputError,
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(
                      color: Color(0xFF2D5EA8),
                      fontSize: 22,
                    ),
                    onChanged: (_) => _clearResult(),
                    onSubmitted: (_) => _convert(),
                  ),
                  const SizedBox(height: 28),

                  // Starting unit dropdown.
                  const _SectionLabel('From'),
                  DropdownButtonFormField<UnitDefinition>(
                    initialValue: _fromUnit,
                    items: units
                        .map(
                          (UnitDefinition unit) =>
                              DropdownMenuItem<UnitDefinition>(
                            value: unit,
                            child: Text(unit.menuLabel),
                          ),
                        )
                        .toList(),
                    selectedItemBuilder: (BuildContext context) => units
                        .map((UnitDefinition unit) => Text(unit.name))
                        .toList(),
                    onChanged: (UnitDefinition? unit) {
                      if (unit == null) {
                        return;
                      }

                      setState(() {
                        _fromUnit = unit;
                        if (_toUnit.category != unit.category) {
                          // Pick a matching target unit if the category changes.
                          _toUnit = preferredTargetUnitFor(unit);
                        }
                        _result = null;
                      });
                    },
                  ),
                  const SizedBox(height: 28),

                  // Target unit dropdown.
                  const _SectionLabel('To'),
                  DropdownButtonFormField<UnitDefinition>(
                    key: ValueKey<String>(
                        '${_fromUnit.category}-${_toUnit.name}'),
                    initialValue: _toUnit,
                    items: _compatibleToUnits
                        .map(
                          (UnitDefinition unit) =>
                              DropdownMenuItem<UnitDefinition>(
                            value: unit,
                            child: Text(unit.menuLabel),
                          ),
                        )
                        .toList(),
                    selectedItemBuilder: (BuildContext context) =>
                        _compatibleToUnits
                            .map((UnitDefinition unit) => Text(unit.name))
                            .toList(),
                    onChanged: (UnitDefinition? unit) {
                      if (unit == null) {
                        return;
                      }

                      setState(() {
                        _toUnit = unit;
                        _result = null;
                      });
                    },
                  ),
                  const SizedBox(height: 32),

                  // Convert button.
                  Align(
                    alignment: Alignment.center,
                    child: ElevatedButton(
                      onPressed: _convert,
                      child: const Text(
                        'Convert',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Result text. It appears only after a valid conversion.
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _result == null
                        ? const SizedBox(height: 42)
                        : Text(
                            _result!.sentence,
                            key: ValueKey<String>(_result!.sentence),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF666666),
                              fontSize: 24,
                              height: 1.25,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Reads the typed number, validates it, then calculates the converted value.
  void _convert() {
    final double? value = double.tryParse(_valueController.text.trim());

    if (value == null) {
      setState(() {
        _inputError = 'Enter a valid number';
        _result = null;
      });
      return;
    }

    setState(() {
      _inputError = null;
      _result = convertMeasurement(value, _fromUnit, _toUnit);
    });
  }

  // Clears old output while the user edits the value.
  void _clearResult() {
    if (_result == null && _inputError == null) {
      return;
    }

    setState(() {
      _inputError = null;
      _result = null;
    });
  }
}

// Reusable centered label used above each form field.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF666666),
          fontSize: 26,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}

// Groups units by the type of measurement being converted.
enum MeasureCategory {
  distance('distance'),
  weight('weight'),
  volume('volume');

  const MeasureCategory(this.label);

  final String label;
}

// Identifies whether a unit belongs to the metric or imperial system.
enum MeasurementSystem {
  metric('metric'),
  imperial('imperial');

  const MeasurementSystem(this.label);

  final String label;
}

class UnitDefinition {
  const UnitDefinition({
    required this.name,
    required this.category,
    required this.system,
    required this.toBaseFactor,
  });

  final String name;
  final MeasureCategory category;
  final MeasurementSystem system;

  // Converts a value from this unit to the category base unit:
  // meters for distance, kilograms for weight, and liters for volume.
  final double toBaseFactor;

  String get menuLabel => '$name (${category.label}, ${system.label})';
}

// Stores the details of one completed conversion.
class ConversionResult {
  const ConversionResult({
    required this.inputValue,
    required this.outputValue,
    required this.fromUnit,
    required this.toUnit,
  });

  final double inputValue;
  final double outputValue;
  final UnitDefinition fromUnit;
  final UnitDefinition toUnit;

  String get sentence =>
      '${formatNumber(inputValue, keepOneDecimal: true)} ${fromUnit.name} '
      'are ${formatNumber(outputValue)} ${toUnit.name}';
}

// List of all units supported by the converter.
const List<UnitDefinition> units = <UnitDefinition>[
  UnitDefinition(
    name: 'meters',
    category: MeasureCategory.distance,
    system: MeasurementSystem.metric,
    toBaseFactor: 1,
  ),
  UnitDefinition(
    name: 'kilometers',
    category: MeasureCategory.distance,
    system: MeasurementSystem.metric,
    toBaseFactor: 1000,
  ),
  UnitDefinition(
    name: 'centimeters',
    category: MeasureCategory.distance,
    system: MeasurementSystem.metric,
    toBaseFactor: 0.01,
  ),
  UnitDefinition(
    name: 'millimeters',
    category: MeasureCategory.distance,
    system: MeasurementSystem.metric,
    toBaseFactor: 0.001,
  ),
  UnitDefinition(
    name: 'miles',
    category: MeasureCategory.distance,
    system: MeasurementSystem.imperial,
    toBaseFactor: 1609.344,
  ),
  UnitDefinition(
    name: 'yards',
    category: MeasureCategory.distance,
    system: MeasurementSystem.imperial,
    toBaseFactor: 0.9144,
  ),
  UnitDefinition(
    name: 'feet',
    category: MeasureCategory.distance,
    system: MeasurementSystem.imperial,
    toBaseFactor: 0.3048,
  ),
  UnitDefinition(
    name: 'inches',
    category: MeasureCategory.distance,
    system: MeasurementSystem.imperial,
    toBaseFactor: 0.0254,
  ),
  UnitDefinition(
    name: 'kilograms',
    category: MeasureCategory.weight,
    system: MeasurementSystem.metric,
    toBaseFactor: 1,
  ),
  UnitDefinition(
    name: 'grams',
    category: MeasureCategory.weight,
    system: MeasurementSystem.metric,
    toBaseFactor: 0.001,
  ),
  UnitDefinition(
    name: 'pounds',
    category: MeasureCategory.weight,
    system: MeasurementSystem.imperial,
    toBaseFactor: 0.45359237,
  ),
  UnitDefinition(
    name: 'ounces',
    category: MeasureCategory.weight,
    system: MeasurementSystem.imperial,
    toBaseFactor: 0.028349523125,
  ),
  UnitDefinition(
    name: 'liters',
    category: MeasureCategory.volume,
    system: MeasurementSystem.metric,
    toBaseFactor: 1,
  ),
  UnitDefinition(
    name: 'milliliters',
    category: MeasureCategory.volume,
    system: MeasurementSystem.metric,
    toBaseFactor: 0.001,
  ),
  UnitDefinition(
    name: 'gallons',
    category: MeasureCategory.volume,
    system: MeasurementSystem.imperial,
    toBaseFactor: 3.785411784,
  ),
  UnitDefinition(
    name: 'quarts',
    category: MeasureCategory.volume,
    system: MeasurementSystem.imperial,
    toBaseFactor: 0.946352946,
  ),
];

// Converts by first changing the input into a base unit, then changing that
// base value into the selected target unit.
ConversionResult convertMeasurement(
  double value,
  UnitDefinition fromUnit,
  UnitDefinition toUnit,
) {
  if (fromUnit.category != toUnit.category) {
    throw ArgumentError('Units must belong to the same measure category.');
  }

  final double valueInBaseUnit = value * fromUnit.toBaseFactor;
  final double convertedValue = valueInBaseUnit / toUnit.toBaseFactor;

  return ConversionResult(
    inputValue: value,
    outputValue: convertedValue,
    fromUnit: fromUnit,
    toUnit: toUnit,
  );
}

// Finds a unit by its display name. This is used to set the default dropdowns.
UnitDefinition findUnit(String name) {
  return units.firstWhere((UnitDefinition unit) => unit.name == name);
}

// Selects a sensible target unit when the user changes measurement categories.
UnitDefinition preferredTargetUnitFor(UnitDefinition fromUnit) {
  return units.firstWhere(
    (UnitDefinition unit) =>
        unit.category == fromUnit.category && unit.system != fromUnit.system,
    orElse: () => fromUnit,
  );
}

// Formats numbers to three decimal places, then removes unnecessary zeroes.
String formatNumber(double value, {bool keepOneDecimal = false}) {
  final String roundedValue = value.toStringAsFixed(3);
  final String trimmedValue = roundedValue.replaceFirst(
    RegExp(r'\.?0+$'),
    '',
  );

  if (keepOneDecimal && !trimmedValue.contains('.')) {
    return '$trimmedValue.0';
  }

  return trimmedValue;
}
