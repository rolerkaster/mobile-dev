import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ConverterScreen extends StatefulWidget {
  final String title;
  final Map<String, double> units;

  const ConverterScreen({super.key, required this.title, required this.units});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  String fromUnit = '';
  String toUnit = '';
  String input = '';
  double result = 0;

  @override
  void initState() {
    super.initState();
    fromUnit = widget.units.keys.first;
    toUnit = widget.units.keys.elementAt(1);
  }

  void _convert() {
    if (input.isEmpty) {
      setState(() {
        result = 0;
      });
      return;
    }
    final value = double.tryParse(input);
    if (value == null) {
      setState(() {
        result = 0;
      });
      return;
    }

    double converted;

    if (widget.title == 'Температура') {
      // Преобразуем через Цельсий как базовую единицу
      double toCelsius(double v, String unit) {
        if (unit.startsWith('Цельсий')) return v;
        if (unit.startsWith('Фаренгейт')) return (v - 32) * 5 / 9;
        if (unit.startsWith('Кельвин')) return v - 273.15;
        return v;
      }

      double fromCelsius(double c, String unit) {
        if (unit.startsWith('Цельсий')) return c;
        if (unit.startsWith('Фаренгейт')) return c * 9 / 5 + 32;
        if (unit.startsWith('Кельвин')) return c + 273.15;
        return c;
      }

      final c = toCelsius(value, fromUnit);
      converted = fromCelsius(c, toUnit);
    } else {
      final base = value * widget.units[fromUnit]!;
      converted = base / widget.units[toUnit]!;
    }

    setState(() {
      result = converted;
    });
  }

  void _onKeyboardPress(String value) {
    setState(() {
      if (value == '⌫') {
        if (input.isNotEmpty) input = input.substring(0, input.length - 1);
      } else if (value == '.') {
        // нельзя ставить точку в начале
        if (input.isEmpty || input.contains('.')) return;
        input += value;
      } else {
        // нельзя ставить 0 в начале без точки
        if (input == '0' && value != '.') return;
        input += value;
      }
      _convert();
    });
  }

  void _swapUnits() {
    setState(() {
      final temp = fromUnit;
      fromUnit = toUnit;
      toUnit = temp;
      _convert();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(widget.title,
            style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // выбор единиц
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: _buildDropdown(fromUnit, (v) {
                      setState(() {
                        fromUnit = v!;
                        _convert();
                      });
                    }),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    onPressed: _swapUnits,
                    icon: const Icon(FontAwesomeIcons.arrowsRotate,
                        color: Colors.purpleAccent),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildDropdown(toUnit, (v) {
                      setState(() {
                        toUnit = v!;
                        _convert();
                      });
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // поле ввода
              _buildCard(
                title: 'Ввод',
                value: input.isEmpty ? '0' : input,
              ),
              const SizedBox(height: 12),

              // поле результата
              _buildCard(
                title: 'Результат',
                value: _formatNumber(result),
              ),

              const Spacer(),

              // клавиатура
              _buildKeyboard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(String value, Function(String?) onChanged) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButton<String>(
        value: value,
        dropdownColor: const Color(0xFF1E1E1E),
        style: const TextStyle(color: Colors.white, fontSize: 14),
        underline: const SizedBox(),
        isExpanded: true,
        iconEnabledColor: Colors.white,
        onChanged: onChanged,
        items: widget.units.keys
            .map((u) => DropdownMenuItem(value: u, child: Text(u)))
            .toList(),
      ),
    );
  }

  Widget _buildCard({required String title, required String value}) {
    return Container(
      width: double.infinity,
      height: 90,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
                color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyboard() {
    const keys = [
      ['7', '8', '9'],
      ['4', '5', '6'],
      ['1', '2', '3'],
      ['.', '0', '⌫'],
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: keys.map((row) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((key) {
              return Padding(
                padding: const EdgeInsets.all(6),
                child: GestureDetector(
                  onTap: () => _onKeyboardPress(key),
                  child: Container(
                    width: 85,
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      key,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        }).toList(),
      ),
    );
  }
}

extension on _ConverterScreenState {
  String _formatNumber(double value) {
    if (value.isNaN || value.isInfinite) return '-';
    // Избегаем -0
    final normalized = (value.abs() < 1e-12) ? 0.0 : value;
    // До 12 знаков после запятой, затем обрезаем нули и точку
    String s = normalized.toStringAsFixed(12);
    s = s.replaceFirst(RegExp(r'\.0+$'),
        '.0'); // сохранить хотя бы одну цифру для чисто целых с .0
    s = s.replaceFirst(RegExp(r'\.$'), ''); // если осталась точка в конце
    s = s.replaceAll(RegExp(r'(?<=\d)0+$'), ''); // убрать хвостовые нули
    s = s.replaceFirst(RegExp(r'\.$'),
        ''); // удалить точку, если после удаления нулей она осталась
    // если получилось пусто (может быть только при 0), вернём 0
    if (s.isEmpty || s == '-0') return '0';
    return s;
  }
}
