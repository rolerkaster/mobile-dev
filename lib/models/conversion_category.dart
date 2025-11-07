import 'package:flutter/material.dart';

class ConversionCategory {
  final String name;
  final IconData icon;
  final Map<String, double> units;

  const ConversionCategory({
    required this.name,
    required this.icon,
    required this.units,
  });
}

final categories = [
  const ConversionCategory(
    name: 'Температура',
    icon: Icons.thermostat,
    units: {
      'Цельсий (°C)': 1,
      'Фаренгейт (°F)': 2,
      'Кельвин (K)': 3,
    },
  ),
  const ConversionCategory(
    name: 'Вес',
    icon: Icons.scale,
    units: {
      'Грамм (г)': 1,
      'Килограмм (кг)': 1000,
      'Фунт (lb)': 453.592,
    },
  ),
  const ConversionCategory(
    name: 'Длина',
    icon: Icons.straighten,
    units: {
      'Метр (м)': 1,
      'Километр (км)': 1000,
      'Миля (mi)': 1609.34,
      'Дюйм (in)': 0.0254,
    },
  ),
  const ConversionCategory(
    name: 'Площадь',
    icon: Icons.square_foot,
    units: {
      'Квадратный метр (м²)': 1,
      'Квадратный километр (км²)': 1e6,
      'Акр (ac)': 4046.86,
    },
  ),
  const ConversionCategory(
    name: 'Время',
    icon: Icons.access_time,
    units: {
      'Секунда (с)': 1,
      'Минута (мин)': 60,
      'Час (ч)': 3600,
    },
  ),
];
