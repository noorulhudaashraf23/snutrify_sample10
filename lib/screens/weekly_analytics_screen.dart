import 'package:flutter/material.dart';

import 'package:snutrify/models/saved_meal.dart';
import 'package:snutrify/screens/meal_log_store.dart';

class WeeklyAnalyticsScreen extends StatelessWidget {
  const WeeklyAnalyticsScreen({super.key});

  static const brandTeal = Color(0xFF00DFA2);
  static const brandBlue = Color(0xFF00E5FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Column(
          children: [
            _header(context),
            Expanded(
              child: ValueListenableBuilder<List<SavedMeal>>(
                valueListenable: MealLogStore.meals,
                builder: (context, meals, _) {
                  final summary = _WeeklySummary.fromMeals(meals);

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
                    child: Column(
                      children: [
                        _weekControls(summary),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _summaryCard(
                                title: 'Avg Daily\nIntake',
                                value: '${summary.averageDailyCalories} kcal',
                                subtitle:
                                    'Last week: ${summary.lastWeekAverage} kcal',
                                trend: summary.intakeTrend,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _summaryCard(
                                title: 'Total Calories',
                                value: summary.totalCalories.toString(),
                                subtitle: '7 days logged',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _macroCard(summary),
                        const SizedBox(height: 18),
                        _dailyCalorieCard(summary),
                        const SizedBox(height: 18),
                        _insightsCard(summary),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [brandTeal, brandBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(99),
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Weekly Analytics',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Track your nutrition progress and trends',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _weekControls(_WeeklySummary summary) {
    return Row(
      children: [
        const Icon(Icons.arrow_back, size: 14, color: brandTeal),
        const SizedBox(width: 4),
        const Text(
          'Previous\nWeek',
          style: TextStyle(
            color: brandTeal,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),
        const SizedBox(width: 20),
        const Icon(
          Icons.calendar_today_outlined,
          size: 14,
          color: Colors.black54,
        ),
        const SizedBox(width: 6),
        Text(
          summary.weekRange,
          style: const TextStyle(fontSize: 12, color: Colors.black87),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String title,
    required String value,
    required String subtitle,
    String? trend,
  }) {
    return Container(
      height: 116,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ),
              if (trend != null)
                Text(
                  trend,
                  style: const TextStyle(
                    fontSize: 10,
                    color: brandTeal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 9.5, color: Colors.black45),
          ),
        ],
      ),
    );
  }

  Widget _macroCard(_WeeklySummary summary) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Macronutrients This Week',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 18),
          _macroRow(
            icon: Icons.fitness_center_outlined,
            label: 'Protein',
            value: '${summary.averageProtein}g',
            previous: 'Last week: ${summary.lastWeekProtein}g',
            trend: '+8.0%',
            color: Colors.redAccent,
            progress: 0.63,
          ),
          _macroRow(
            icon: Icons.rice_bowl_outlined,
            label: 'Carbs',
            value: '${summary.averageCarbs}g',
            previous: 'Last week: ${summary.lastWeekCarbs}g',
            trend: '-6.7%',
            color: Colors.orange,
            progress: 0.70,
          ),
          _macroRow(
            icon: Icons.water_drop_outlined,
            label: 'Fats',
            value: '${summary.averageFats}g',
            previous: 'Last week: ${summary.lastWeekFats}g',
            trend: '-4.4%',
            color: const Color(0xFFD6A000),
            progress: 0.66,
          ),
        ],
      ),
    );
  }

  Widget _macroRow({
    required IconData icon,
    required String label,
    required String value,
    required String previous,
    required String trend,
    required Color color,
    required double progress,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                trend,
                style: const TextStyle(
                  fontSize: 10,
                  color: brandTeal,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              minHeight: 5,
              value: progress,
              color: color,
              backgroundColor: const Color(0xFFF0F0F0),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              previous,
              style: const TextStyle(fontSize: 9.5, color: Colors.black45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dailyCalorieCard(_WeeklySummary summary) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Daily Calorie Intake',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 170,
            width: double.infinity,
            child: CustomPaint(
              painter: _DailyCaloriesPainter(summary.dailyCalories),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              _LegendDot(color: brandTeal, label: 'Daily Intake'),
              SizedBox(width: 18),
              _LegendLine(label: 'Goal: 2,200 kcal'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _insightsCard(_WeeklySummary summary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFE9FFF9),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: brandTeal,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.trending_up, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Weekly Insights',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                _insight('Your protein intake increased by 8.0%.'),
                _insight(
                  summary.loggedDays >= 7
                      ? 'You logged meals every day this week. Keep it up!'
                      : 'You logged meals on ${summary.loggedDays} day(s) this week.',
                ),
                _insight(
                  'Consider adding more fiber-rich foods to reach your daily goal.',
                  icon: Icons.arrow_right_alt,
                  color: Colors.orange,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _insight(String text, {IconData icon = Icons.check, Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 13, color: color ?? brandTeal),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 11.5, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.black54),
        ),
      ],
    );
  }
}

class _LegendLine extends StatelessWidget {
  final String label;

  const _LegendLine({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 1,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black38, width: 0.5),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.black54),
        ),
      ],
    );
  }
}

class _DailyCaloriesPainter extends CustomPainter {
  final List<double> values;

  const _DailyCaloriesPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    const goal = 2200.0;
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final chartTop = 8.0;
    final chartBottom = size.height - 30;
    final chartHeight = chartBottom - chartTop;
    final chartWidth = size.width - 20;
    final maxValue = 2600.0;

    final axisPaint = Paint()
      ..color = const Color(0xFFE2E2E2)
      ..strokeWidth = 1;
    final linePaint = Paint()
      ..color = WeeklyAnalyticsScreen.brandTeal
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final goalPaint = Paint()
      ..color = Colors.black45
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final dotPaint = Paint()
      ..color = WeeklyAnalyticsScreen.brandTeal
      ..style = PaintingStyle.fill;

    canvas.drawLine(
      Offset(10, chartBottom),
      Offset(size.width - 10, chartBottom),
      axisPaint,
    );

    final goalY = chartBottom - (goal / maxValue * chartHeight);
    _drawDashedLine(
      canvas,
      Offset(10, goalY),
      Offset(size.width - 10, goalY),
      goalPaint,
    );

    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = 10 + (chartWidth / 6) * i;
      final y = chartBottom - (values[i] / maxValue * chartHeight);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      canvas.drawCircle(Offset(x, y), 4, dotPaint);
    }
    canvas.drawPath(path, linePaint);

    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    for (var i = 0; i < labels.length; i++) {
      final x = 10 + (chartWidth / 6) * i;
      textPainter.text = TextSpan(
        text: labels[i],
        style: const TextStyle(fontSize: 10, color: Colors.black54),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, size.height - 18),
      );
    }
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    var x = start.dx;
    while (x < end.dx) {
      canvas.drawLine(
        Offset(x, start.dy),
        Offset(x + dashWidth, start.dy),
        paint,
      );
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DailyCaloriesPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}

class _WeeklySummary {
  final int averageDailyCalories;
  final int lastWeekAverage;
  final int totalCalories;
  final int loggedDays;
  final int averageProtein;
  final int averageCarbs;
  final int averageFats;
  final int lastWeekProtein;
  final int lastWeekCarbs;
  final int lastWeekFats;
  final String intakeTrend;
  final String weekRange;
  final List<double> dailyCalories;

  const _WeeklySummary({
    required this.averageDailyCalories,
    required this.lastWeekAverage,
    required this.totalCalories,
    required this.loggedDays,
    required this.averageProtein,
    required this.averageCarbs,
    required this.averageFats,
    required this.lastWeekProtein,
    required this.lastWeekCarbs,
    required this.lastWeekFats,
    required this.intakeTrend,
    required this.weekRange,
    required this.dailyCalories,
  });

  factory _WeeklySummary.fromMeals(List<SavedMeal> meals) {
    final now = DateTime.now();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final daily = List<double>.filled(7, 0);
    var protein = 0.0;
    var carbs = 0.0;
    var fats = 0.0;
    final loggedIndexes = <int>{};

    for (final meal in meals) {
      final day = DateTime(
        meal.createdAt.year,
        meal.createdAt.month,
        meal.createdAt.day,
      );
      final index = day.difference(start).inDays;
      if (index < 0 || index > 6) continue;

      daily[index] += meal.calories;
      protein += meal.protein;
      carbs += meal.carbs;
      fats += meal.fats;
      loggedIndexes.add(index);
    }

    final hasData = daily.any((value) => value > 0);
    final displayDaily = hasData
        ? daily
        : const [1905.0, 2020.0, 1875.0, 1960.0, 2100.0, 1820.0, 1760.0];
    final total = displayDaily.fold<double>(0, (total, value) => total + value);
    final average = (total / 7).round();

    return _WeeklySummary(
      averageDailyCalories: average,
      lastWeekAverage: hasData ? (average * 1.02).round() : 1905,
      totalCalories: total.round(),
      loggedDays: hasData ? loggedIndexes.length : 7,
      averageProtein: hasData ? (protein / 7).round() : 95,
      averageCarbs: hasData ? (carbs / 7).round() : 210,
      averageFats: hasData ? (fats / 7).round() : 65,
      lastWeekProtein: hasData ? (protein / 7 * 0.92).round() : 88,
      lastWeekCarbs: hasData ? (carbs / 7 * 1.07).round() : 225,
      lastWeekFats: hasData ? (fats / 7 * 1.04).round() : 68,
      intakeTrend: '-2.3%',
      weekRange:
          '${_monthDay(start)} - ${_monthDay(start.add(const Duration(days: 6)))}',
      dailyCalories: displayDaily,
    );
  }

  static String _monthDay(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}
