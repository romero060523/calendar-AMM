import 'package:flutter/material.dart';
import 'dart:ui';

void main() {
  runApp(const CalendarApp());
}

class CalendarApp extends StatelessWidget {
  const CalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const CalendarScreen(),
    );
  }
}

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen>
    with TickerProviderStateMixin {
  // Estado
  bool _isMonthView = true;
  DateTime _focusedMonth = DateTime.now();
  final DateTime _today = DateTime.now();

  // Animaciones
  late AnimationController _toggleController;
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  // Colores
  static const Color _bg = Color(0xFF0A0A0F);
  static const Color _surface = Color(0xFF13131A);
  static const Color _neonCyan = Color(0xFF06B6D4);
  static const Color _neonViolet = Color(0xFF7C3AED);
  static const Color _textPrimary = Color(0xFFF1F5F9);
  static const Color _textSecondary = Color(0xFF64748B);

  final List<String> _weekDays = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
  final List<String> _months = [
    'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
    'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
  ];

  // Dots decorativos por día (simulados)
  final Map<int, List<Color>> _eventDots = {
    3: [_neonCyan],
    7: [_neonViolet, _neonCyan],
    12: [_neonCyan],
    15: [_neonViolet],
    21: [_neonCyan, _neonViolet],
    27: [_neonViolet],
  };

  @override
  void initState() {
    super.initState();
    _toggleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _toggleController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _prevMonth() => setState(() {
        _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
      });

  void _nextMonth() => setState(() {
        _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
      });

  bool _isToday(int day) =>
      day == _today.day &&
      _focusedMonth.month == _today.month &&
      _focusedMonth.year == _today.year;

  // ── Helpers para el grid mensual ──────────────────────────────────
  int get _daysInMonth =>
      DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);

  int get _firstWeekdayOfMonth {
    int wd = DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday;
    return wd - 1; // lunes = 0
  }

  // ── Build principal ───────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Stack(
          children: [
            // Fondo con orbes de luz
            _buildBackgroundOrbs(),
            // Contenido
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 28),
                  _buildToggle(),
                  const SizedBox(height: 28),
                  _buildWeekDayLabels(),
                  const SizedBox(height: 16),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.04),
                          end: Offset.zero,
                        ).animate(anim),
                        child: child,
                      ),
                    ),
                    child: _isMonthView
                        ? _buildMonthGrid(key: const ValueKey('month'))
                        : _buildWeekRow(key: const ValueKey('week')),
                  ),
                  const SizedBox(height: 32),
                  _buildEventSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Orbes de fondo ────────────────────────────────────────────────
  Widget _buildBackgroundOrbs() {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (_, __) => Stack(
        children: [
          Positioned(
            top: -60,
            right: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  _neonViolet.withOpacity(0.18 * _glowAnimation.value),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          Positioned(
            bottom: 80,
            left: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  _neonCyan.withOpacity(0.14 * _glowAnimation.value),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _months[_focusedMonth.month - 1].toUpperCase(),
              style: const TextStyle(
                fontFamily: 'Courier',
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: _textPrimary,
                letterSpacing: 4,
              ),
            ),
            Text(
              '${_focusedMonth.year}',
              style: const TextStyle(
                fontFamily: 'Courier',
                fontSize: 14,
                color: _textSecondary,
                letterSpacing: 6,
              ),
            ),
          ],
        ),
        Row(
          children: [
            _buildNavButton(Icons.chevron_left, _prevMonth),
            const SizedBox(width: 8),
            _buildNavButton(Icons.chevron_right, _nextMonth),
          ],
        ),
      ],
    );
  }

  Widget _buildNavButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Icon(icon, color: _textPrimary, size: 20),
          ),
        ),
      ),
    );
  }

  // ── Toggle ────────────────────────────────────────────────────────
  Widget _buildToggle() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Row(
            children: [
              _buildToggleOption('MES', true),
              _buildToggleOption('SEMANA', false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggleOption(String label, bool isMonth) {
    final bool active = _isMonthView == isMonth;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _isMonthView = isMonth),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: active
                ? const LinearGradient(
                    colors: [_neonViolet, _neonCyan],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            boxShadow: active
                ? [
                    BoxShadow(
                      color: _neonCyan.withOpacity(0.3),
                      blurRadius: 12,
                      spreadRadius: 0,
                    )
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
                color: active ? Colors.white : _textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Labels de días ────────────────────────────────────────────────
  Widget _buildWeekDayLabels() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: _weekDays
          .map((d) => SizedBox(
                width: 36,
                child: Text(
                  d,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _textSecondary,
                    letterSpacing: 2,
                  ),
                ),
              ))
          .toList(),
    );
  }

  // ── Grid mensual ──────────────────────────────────────────────────
  Widget _buildMonthGrid({Key? key}) {
    final int totalCells = _firstWeekdayOfMonth + _daysInMonth;
    final int rows = (totalCells / 7).ceil();

    return SizedBox(
      key: key,
      child: Column(
        children: List.generate(rows, (row) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (col) {
                final int cellIndex = row * 7 + col;
                final int day = cellIndex - _firstWeekdayOfMonth + 1;
                if (day < 1 || day > _daysInMonth) {
                  return const SizedBox(width: 36, height: 36);
                }
                return _buildDayCell(day);
              }),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDayCell(int day) {
    final bool today = _isToday(day);
    final List<Color>? dots = _eventDots[day];

    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (_, __) => Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: today
                ? BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [_neonViolet, _neonCyan],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _neonCyan.withOpacity(0.5 * _glowAnimation.value),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                      BoxShadow(
                        color: _neonViolet.withOpacity(0.3 * _glowAnimation.value),
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ],
                  )
                : null,
            child: Center(
              child: Text(
                '$day',
                style: TextStyle(
                  fontFamily: 'Courier',
                  fontSize: 14,
                  fontWeight: today ? FontWeight.bold : FontWeight.normal,
                  color: today ? Colors.white : _textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          // Dots de eventos
          if (dots != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: dots
                  .map((c) => Container(
                        width: 4,
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: c.withOpacity(0.8),
                        ),
                      ))
                  .toList(),
            )
          else
            const SizedBox(height: 7),
        ],
      ),
    );
  }

  // ── Vista semanal ─────────────────────────────────────────────────
  Widget _buildWeekRow({Key? key}) {
    // Semana que contiene _today o el primer día del mes
    final DateTime base = (_focusedMonth.month == _today.month &&
            _focusedMonth.year == _today.year)
        ? _today
        : DateTime(_focusedMonth.year, _focusedMonth.month, 1);

    final int weekday = base.weekday - 1;
    final DateTime monday = base.subtract(Duration(days: weekday));

    return SizedBox(
      key: key,
      height: 100,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(7, (i) {
          final DateTime day = monday.add(Duration(days: i));
          final bool today = day.day == _today.day &&
              day.month == _today.month &&
              day.year == _today.year;

          return AnimatedBuilder(
            animation: _glowAnimation,
            builder: (_, __) => ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 40,
                  height: 90,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: today
                        ? const LinearGradient(
                            colors: [_neonViolet, _neonCyan],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          )
                        : LinearGradient(colors: [
                            Colors.white.withOpacity(0.06),
                            Colors.white.withOpacity(0.03),
                          ]),
                    border: Border.all(
                      color: today
                          ? _neonCyan.withOpacity(0.6 * _glowAnimation.value)
                          : Colors.white.withOpacity(0.08),
                      width: today ? 1.5 : 1,
                    ),
                    boxShadow: today
                        ? [
                            BoxShadow(
                              color: _neonCyan
                                  .withOpacity(0.4 * _glowAnimation.value),
                              blurRadius: 20,
                              spreadRadius: 2,
                            )
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _weekDays[i],
                        style: TextStyle(
                          fontFamily: 'Courier',
                          fontSize: 10,
                          letterSpacing: 1,
                          color: today ? Colors.white70 : _textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${day.day}',
                        style: TextStyle(
                          fontFamily: 'Courier',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: today ? Colors.white : _textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── Sección de eventos decorativa ─────────────────────────────────
  Widget _buildEventSection() {
    final List<Map<String, dynamic>> events = [
      {'title': 'Reunión de equipo', 'color': _neonViolet, 'time': '09:00'},
      {'title': 'Entrega de proyecto', 'color': _neonCyan, 'time': '14:30'},
      {'title': 'Code review', 'color': _neonViolet, 'time': '17:00'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'HOY',
          style: TextStyle(
            fontFamily: 'Courier',
            fontSize: 11,
            letterSpacing: 4,
            color: _textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        ...events.map((e) => _buildEventTile(e)),
      ],
    );
  }

  Widget _buildEventTile(Map<String, dynamic> e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.07)),
            ),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: LinearGradient(
                      colors: [e['color'], _neonCyan],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (e['color'] as Color).withOpacity(0.5),
                        blurRadius: 8,
                      )
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    e['title'],
                    style: const TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 13,
                      color: _textPrimary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Text(
                  e['time'],
                  style: const TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 12,
                    color: _textSecondary,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}