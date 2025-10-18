import 'package:calculator_katkov/button_values.dart';
import 'package:flutter/material.dart';
import 'dart:math';

class CalculatorScreen extends StatefulWidget {
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String number1 = "";
  String operand = "";
  String number2 = "";

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                reverse: true,
                child: Container(
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    '$number1$operand$number2'.isEmpty
                        ? '0'
                        : '$number1$operand$number2',
                    style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.end,
                  ),
                ),
              ),
            ),

            Wrap(
              children: Btn.buttonValues
                  .map(
                    (value) => SizedBox(
                      width: value == Btn.n0
                          ? screenSize.width / 2
                          : (screenSize.width / 4),
                      height: screenSize.width / 5,
                      child: buildButton(value),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildButton(value) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Material(
        color: getBtnColor(value),
        clipBehavior: Clip.hardEdge,
        shape: OutlineInputBorder(
          borderRadius: BorderRadius.circular(100),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        child: InkWell(
          onTap: () => OnBtnTap(value),
          child: Center(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
            ),
          ),
        ),
      ),
    );
  }

  void OnBtnTap(String value) {
    if (value == Btn.del) {
      delete();
      return;
    }

    if (value == Btn.clr) {
      clearAll();
      return;
    }

    if (value == Btn.sqrt) {
      calculateSqrt();
      return;
    }

    if (value == Btn.calculate) {
      calculate();
      return;
    }
    appendValue(value);
  }

  void calculateSqrt() {
    if (number1.isEmpty) return;

    final double num = double.parse(number1);
    String result;

    if (num < 0) {
      result = "Не определено";
    } else {
      result = sqrt(num).toString();
    }

    if (result.endsWith('.0')) {
      result = result.substring(0, result.length - 2);
    }

    setState(() {
      number1 = result;
      operand = '';
      number2 = '';
    });
  }

  void calculate() {
    if (number1.isEmpty) return;
    if (operand.isEmpty) return;
    if (number2.isEmpty) return;

    final double num1 = double.parse(number1);
    final double num2 = double.parse(number2);

    String result;
    try {
      switch (operand) {
        case Btn.add:
          result = (num1 + num2).toString();
          break;
        case Btn.subtract:
          result = (num1 - num2).toString();
          break;
        case Btn.multiply:
          result = (num1 * num2).toString();
          break;
        // case Btn.sqrt:
        //   if (num2 == 0) {
        //     result = "Не определено";
        //   } else if (num1 < 0 && num2 % 2 == 0) {
        //     result = "Не определено";
        //   } else {
        //     result = pow(num1, 1 / num2).toString();
        //   }
        //   break;
        case Btn.divide:
          if (num2 == 0) {
            result = "Не определено";
          } else {
            result = (num1 / num2).toString();
          }
          break;
        default:
          result = "0";
      }

      if (result != "Не определено") {
        double resultValue = double.parse(result);
        if (resultValue == resultValue.truncateToDouble()) {
          result = resultValue.truncate().toString();
        }
      }
    } catch (e) {
      result = "Ошибка";
    }

    setState(() {
      number1 = "$result";

      if (number1.endsWith('.0')) {
        number1 = number1.substring(0, number1.length - 2);
      }

      operand = '';
      number2 = '';
    });
  }

  //clears all output
  void clearAll() {
    setState(() {
      number1 = '';
      operand = '';
      number2 = '';
    });
  }

  //delete one from the end
  void delete() {
    if (number2.isNotEmpty) {
      number2 = number2.substring(0, number2.length - 1);
    } else if (operand.isNotEmpty) {
      operand = '';
    } else if (number1.isNotEmpty) {
      number1 = number1.substring(0, number1.length - 1);
    }

    setState(() {});
  }

  void appendValue(String value) {
    if (value != Btn.dot && int.tryParse(value) == null) {
      if (value == Btn.subtract && number1.isEmpty && operand.isEmpty) {
        number1 = '-';
      } else if (value == Btn.subtract &&
          operand.isNotEmpty &&
          number2.isEmpty) {
        number2 = '-';
      } else if (operand.isNotEmpty && number2.isNotEmpty) {
        calculate();
        operand = value;
      } else if (number1.isNotEmpty && number1 != '-' && operand.isEmpty) {
        operand = value;
      }
    } else {
      if (operand.isEmpty) {
        if (number1.isEmpty || number1 == "0" || number1 == "-") {
          if (value == Btn.dot) {
            number1 = (number1 == "-") ? "-0." : "0.";
          } else {
            number1 = (number1 == "-") ? "-$value" : value;
          }
        } else {
          if (value == Btn.dot && number1.contains(Btn.dot)) return;
          if (value == Btn.dot && (number1 == "-0" || number1 == "0")) {
            number1 = (number1 == "-0") ? "-0." : "0.";
          } else {
            number1 += value;
          }
        }
      } else {
        if (number2.isEmpty || number2 == "0" || number2 == "-") {
          if (value == Btn.dot) {
            number2 = (number2 == "-") ? "-0." : "0.";
          } else {
            number2 = (number2 == "-") ? "-$value" : value;
          }
        } else {
          if (value == Btn.dot && number2.contains(Btn.dot)) return;
          if (value == Btn.dot && (number2 == "-0" || number2 == "0")) {
            number2 = (number2 == "-0") ? "-0." : "0.";
          } else {
            number2 += value;
          }
        }
      }
    }

    setState(() {});
  }

  Color getBtnColor(value) {
    return [Btn.del, Btn.clr].contains(value)
        ? Colors.blueGrey
        : [
            Btn.sqrt,
            Btn.multiply,
            Btn.add,
            Btn.subtract,
            Btn.divide,
            Btn.calculate,
          ].contains(value)
        ? Colors.orange
        : Colors.black87;
  }
}
