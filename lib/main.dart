import 'package:flutter/material.dart';

void main() {
  runApp(const CalendarApp());
}

class CalendarApp extends StatelessWidget {
  const CalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calendar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212), // Черный фон
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF7B2CBF), // Фиолетовый
          secondary: Color(0xFF9D4EDD), // Светло-фиолетовый
          surface: Color(0xFF1E1E1E), // Темно-серый
        ),
      ),
      home: const CalendarScreen(),
    );
  }
}

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  final DateTime _currentDate = DateTime.now();

  // Русские названия месяцев
  final List<String> _monthNames = [
    'Январь',
    'Февраль',
    'Март',
    'Апрель',
    'Май',
    'Июнь',
    'Июль',
    'Август',
    'Сентябрь',
    'Октябрь',
    'Ноябрь',
    'Декабрь',
  ];

  // Русские названия дней недели (сокращенные)
  final List<String> _weekDays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  bool get _isCurrentMonth {
    return _selectedDate.year == _currentDate.year &&
        _selectedDate.month == _currentDate.month;
  }

  void _previousMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1);
    });
  }

  void _previousYear() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year - 1, _selectedDate.month);
    });
  }

  void _nextYear() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year + 1, _selectedDate.month);
    });
  }

  void _goToCurrentMonth() {
    setState(() {
      _selectedDate = DateTime(_currentDate.year, _currentDate.month);
    });
  }

  void _selectYear() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return YearPickerDialog(
          selectedYear: _selectedDate.year,
          currentYear: _currentDate.year,
          onYearSelected: (int year) {
            setState(() {
              _selectedDate = DateTime(year, _selectedDate.month);
            });
            Navigator.of(context).pop();
          },
        );
      },
    );
  }

  /// Генерирует список всех дней для отображения в календарной сетке
  /// Включает дни предыдущего месяца (для заполнения первой недели),
  /// все дни текущего месяца и дни следующего месяца (для заполнения сетки до 42 дней)
  List<DateTime> _getDaysInMonth() {
    // Первый день выбранного месяца (1-е число)
    final firstDayOfMonth = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      1,
    );

    // ТРЮК для получения последнего дня месяца:
    // DateTime с месяцем + 1 и днем 0 автоматически возвращает последний день предыдущего месяца
    // Например: DateTime(2024, 3, 0) = 29 февраля 2024 (последний день февраля)
    // DateTime(2024, 2, 0) = 31 января 2024 (последний день января)
    // Это стандартный способ в Dart для получения количества дней в месяце
    final lastDayOfMonth = DateTime(
      _selectedDate.year,
      _selectedDate.month + 1,
      0,
    );
    // lastDayOfMonth.day содержит количество дней в текущем месяце (28-31)

    // Получаем день недели первого дня месяца
    // weekday возвращает: 1 = понедельник, 2 = вторник, ..., 7 = воскресенье
    final firstWeekday = firstDayOfMonth.weekday;

    final days = <DateTime>[];

    // ТРЮК для получения количества дней в предыдущем месяце:
    // DateTime с текущим месяцем и днем 0 возвращает последний день предыдущего месяца
    final daysInPreviousMonth = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      0,
    ).day;

    // Вычисляем, сколько дней предыдущего месяца нужно добавить,
    // чтобы первая неделя календаря начиналась с понедельника
    // Если первый день месяца - понедельник (1), добавляем 0 дней
    // Если первый день - вторник (2), добавляем 1 день предыдущего месяца
    // Если первый день - воскресенье (7), добавляем 6 дней предыдущего месяца
    final daysToAddFromPreviousMonth = firstWeekday == 7 ? 6 : firstWeekday - 1;

    // Добавляем дни предыдущего месяца (от последних чисел)
    // Например, если нужно добавить 3 дня, добавляем 29, 30, 31 предыдущего месяца
    final previousMonth = DateTime(_selectedDate.year, _selectedDate.month - 1);
    for (int i = daysToAddFromPreviousMonth; i > 0; i--) {
      days.add(
        DateTime(
          previousMonth.year,
          previousMonth.month,
          daysInPreviousMonth - i + 1,
        ),
      );
    }

    // Добавляем все дни текущего месяца (от 1 до последнего дня)
    for (int i = 1; i <= lastDayOfMonth.day; i++) {
      days.add(DateTime(_selectedDate.year, _selectedDate.month, i));
    }

    // Заполняем оставшиеся места днями следующего месяца
    // Календарная сетка всегда содержит 42 дня (6 недель × 7 дней)
    // Это гарантирует, что календарь всегда имеет одинаковый размер
    final remainingDays = 42 - days.length;
    for (int i = 1; i <= remainingDays; i++) {
      final nextMonth = DateTime(_selectedDate.year, _selectedDate.month + 1);
      days.add(DateTime(nextMonth.year, nextMonth.month, i));
    }

    return days;
  }

  bool _isToday(DateTime date) {
    return date.year == _currentDate.year &&
        date.month == _currentDate.month &&
        date.day == _currentDate.day;
  }

  bool _isCurrentMonthDay(DateTime date) {
    return date.year == _selectedDate.year && date.month == _selectedDate.month;
  }

  @override
  Widget build(BuildContext context) {
    final days = _getDaysInMonth();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Calendar',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF121212), Color(0xFF1E1E1E)],
          ),
        ),
        child: Column(
          children: [
            // Заголовок с месяцем и годом
            Container(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.keyboard_double_arrow_left,
                          color: Color(0xFF9D4EDD),
                        ),
                        onPressed: _previousYear,
                        iconSize: 32,
                        tooltip: 'Предыдущий год',
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.chevron_left,
                          color: Color(0xFF9D4EDD),
                        ),
                        onPressed: _previousMonth,
                        iconSize: 32,
                        tooltip: 'Предыдущий месяц',
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: _selectYear,
                    child: Column(
                      children: [
                        Text(
                          _monthNames[_selectedDate.month - 1],
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF9D4EDD),
                          ),
                        ),
                        Text(
                          _selectedDate.year.toString(),
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.chevron_right,
                          color: Color(0xFF9D4EDD),
                        ),
                        onPressed: _nextMonth,
                        iconSize: 32,
                        tooltip: 'Следующий месяц',
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.keyboard_double_arrow_right,
                          color: Color(0xFF9D4EDD),
                        ),
                        onPressed: _nextYear,
                        iconSize: 32,
                        tooltip: 'Следующий год',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Кнопка возврата к текущему месяцу
            if (!_isCurrentMonth)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: ElevatedButton.icon(
                  onPressed: _goToCurrentMonth,
                  icon: const Icon(Icons.today, color: Colors.white),
                  label: const Text(
                    'Сегодня',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7B2CBF),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

            // Дни недели
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 8.0,
              ),
              child: Row(
                children: _weekDays.map((day) {
                  return Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            // Календарная сетка
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                  ),
                  itemCount: days.length,
                  itemBuilder: (context, index) {
                    final date = days[index];
                    final isToday = _isToday(date);
                    final isCurrentMonth = _isCurrentMonthDay(date);

                    return Container(
                      decoration: BoxDecoration(
                        color: isToday
                            ? const Color(0xFF7B2CBF)
                            : isCurrentMonth
                            ? const Color(0xFF1E1E1E)
                            : const Color(0xFF121212),
                        borderRadius: BorderRadius.circular(8),
                        border: isToday
                            ? Border.all(
                                color: const Color(0xFF9D4EDD),
                                width: 2,
                              )
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          date.day.toString(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: isToday
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isToday
                                ? Colors.white
                                : isCurrentMonth
                                ? Colors.white
                                : Colors.white38,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class YearPickerDialog extends StatefulWidget {
  final int selectedYear;
  final int currentYear;
  final Function(int) onYearSelected;

  const YearPickerDialog({
    super.key,
    required this.selectedYear,
    required this.currentYear,
    required this.onYearSelected,
  });

  @override
  State<YearPickerDialog> createState() => _YearPickerDialogState();
}

class _YearPickerDialogState extends State<YearPickerDialog> {
  late int _selectedYear;
  late ScrollController _scrollController;

  // Диапазон годов: от 1900 до 2100 (включительно) = 201 элемент
  static const int _startYear = 1900;
  static const int _endYear = 2100;
  static const int _itemCount = _endYear - _startYear + 1;
  // Примерная высота одного элемента ListTile (нужно для расчета прокрутки)
  static const double _itemHeight = 56.0;

  @override
  void initState() {
    super.initState();
    _selectedYear = widget.selectedYear;
    _scrollController = ScrollController();
    // Прокручиваем к выбранному году после построения виджета
    // Используем два калбека: сначала ждем построения списка, потом прокручиваем
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Ждем еще один кадр, чтобы список точно был построен и прокрутка была доступна
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          // Прокручиваем к выбранному году (который сейчас отображается в календаре)
          // Это позволяет видеть текущую позицию в календаре
          final yearToShow = widget.selectedYear;
          final index = yearToShow - _startYear;
          final offset = index * _itemHeight;

          // Центрируем выбранный год: отнимаем половину высоты видимой области
          // Высота видимой области диалога примерно 400 - заголовок - отступы ≈ 320
          final visibleHeight = 320.0;
          final centeredOffset = (offset - visibleHeight / 2 + _itemHeight / 2)
              .clamp(0.0, _scrollController.position.maxScrollExtent);

          _scrollController.animateTo(
            centeredOffset,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 300,
        height: 400,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Выберите год',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF9D4EDD),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                itemCount: _itemCount,
                itemExtent:
                    _itemHeight, // Фиксированная высота для точного расчета прокрутки
                itemBuilder: (context, index) {
                  final year = _startYear + index;
                  final isSelected = year == _selectedYear;
                  final isCurrentYear = year == widget.currentYear;

                  return ListTile(
                    title: Center(
                      child: Text(
                        year.toString(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected
                              ? const Color(0xFF9D4EDD)
                              : isCurrentYear
                              ? Colors.white
                              : Colors.white70,
                        ),
                      ),
                    ),
                    onTap: () {
                      setState(() {
                        _selectedYear = year;
                      });
                      widget.onYearSelected(year);
                    },
                    tileColor: isSelected
                        ? Color.fromRGBO(123, 44, 191, 0.3)
                        : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Отмена',
                style: TextStyle(color: Color(0xFF9D4EDD)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
