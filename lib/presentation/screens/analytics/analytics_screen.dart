import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/analytics_provider.dart';
import '../../../application/providers/user_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(analyticsProvider);
    final userAsync = ref.watch(userProvider);
    final userProgress = userAsync.value;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D14),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Insights',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Session #${analytics.totalSessions}',
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6200EA), Color(0xFF03DAC6)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'LIVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Live Session Row
              Row(
                children: [
                  Expanded(
                    child: _HeroMetric(
                      label: 'This Session',
                      value: '${analytics.sessionCardCount}',
                      unit: 'cards',
                      icon: Icons.touch_app_rounded,
                      color: const Color(0xFF03DAC6),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _HeroMetric(
                      label: 'Session Time',
                      value: _formatDuration(analytics.sessionDurationSeconds),
                      unit: 'min:sec',
                      icon: Icons.timer_rounded,
                      color: const Color(0xFFAB47BC),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _HeroMetric(
                      label: 'Avg / Session',
                      value: analytics.avgCardsPerSession.toStringAsFixed(1),
                      unit: 'cards',
                      icon: Icons.bar_chart_rounded,
                      color: const Color(0xFFFFA726),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 7-Day Cards Bar Chart
              _SectionCard(
                title: '7-Day Card Activity',
                subtitle: 'Cards swiped per day',
                child: SizedBox(
                  height: 140,
                  child: _BarChart(data: analytics.weeklyCardCounts),
                ),
              ),
              const SizedBox(height: 16),

              // XP Sparkline
              _SectionCard(
                title: 'XP Earned This Week',
                subtitle: 'Daily experience points',
                child: SizedBox(
                  height: 100,
                  child: _Sparkline(data: analytics.weeklyXp, color: const Color(0xFF6200EA)),
                ),
              ),
              const SizedBox(height: 16),

              // Retention funnel (simulated)
              _SectionCard(
                title: 'Retention Funnel',
                subtitle: 'Simulated industry benchmarks',
                child: Column(
                  children: [
                    _RetentionBar(label: 'D1 Retention', value: 0.72, color: const Color(0xFF4CAF50)),
                    const SizedBox(height: 10),
                    _RetentionBar(label: 'D7 Retention', value: 0.41, color: const Color(0xFFFFA726)),
                    const SizedBox(height: 10),
                    _RetentionBar(label: 'D30 Retention', value: 0.19, color: const Color(0xFFE53935)),
                    const SizedBox(height: 8),
                    const Text(
                      '* Industry averages shown. Actual tracking requires backend.',
                      style: TextStyle(color: Colors.white24, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Session Gauge + Total Stats
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _SectionCard(
                      title: 'Engagement',
                      subtitle: 'Score',
                      child: Center(
                        child: SizedBox(
                          width: 110,
                          height: 110,
                          child: _CircularGauge(
                            value: (analytics.sessionCardCount / 30).clamp(0.0, 1.0),
                            label: '${analytics.sessionCardCount}',
                            sublabel: '/ 30 goal',
                            color: const Color(0xFF03DAC6),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SectionCard(
                      title: 'All Time',
                      subtitle: 'Total stats',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _StatRow(
                            icon: Icons.visibility_rounded,
                            label: 'Cards Viewed',
                            value: '${userProgress?.cardsViewed ?? 0}',
                            color: const Color(0xFF03DAC6),
                          ),
                          const SizedBox(height: 10),
                          _StatRow(
                            icon: Icons.quiz_rounded,
                            label: 'Quizzes',
                            value: '${userProgress?.quizzesAnswered ?? 0}',
                            color: const Color(0xFFFFA726),
                          ),
                          const SizedBox(height: 10),
                          _StatRow(
                            icon: Icons.bolt_rounded,
                            label: 'Total XP',
                            value: '${userProgress?.xp ?? 0}',
                            color: const Color(0xFFAB47BC),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}

// ── Widgets ───────────────────────────────────────────────────────────────

class _HeroMetric extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;

  const _HeroMetric({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF161620),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(unit, style: const TextStyle(color: Colors.white38, fontSize: 10)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF161620),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white38, fontSize: 11),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _RetentionBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _RetentionBar({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ),
        Expanded(
          child: Stack(
            children: [
              Container(height: 8, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(4))),
              FractionallySizedBox(
                widthFactor: value,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(value * 100).toInt()}%',
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatRow({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 6),
        Expanded(child: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11))),
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }
}

// ── Custom Painters ────────────────────────────────────────────────────────

class _BarChart extends StatelessWidget {
  final List<int> data;
  const _BarChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final maxVal = data.reduce(math.max).toDouble().clamp(1.0, double.infinity);
    final todayIndex = DateTime.now().weekday - 1;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(7, (i) {
        final isToday = i == todayIndex;
        final barHeight = (data[i] / maxVal) * 100;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${data[i]}',
                  style: TextStyle(
                    fontSize: 9,
                    color: isToday ? const Color(0xFF03DAC6) : Colors.white38,
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: Duration(milliseconds: 400 + i * 60),
                  curve: Curves.easeOutCubic,
                  height: barHeight.clamp(4.0, 100.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: isToday
                          ? [const Color(0xFF03DAC6), const Color(0xFF6200EA)]
                          : [Colors.white12, Colors.white24],
                    ),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: isToday
                        ? [BoxShadow(color: const Color(0xFF03DAC6).withOpacity(0.4), blurRadius: 8)]
                        : null,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  days[i],
                  style: TextStyle(
                    color: isToday ? Colors.white : Colors.white38,
                    fontSize: 11,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _Sparkline extends StatelessWidget {
  final List<int> data;
  final Color color;
  const _Sparkline({required this.data, required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SparklinePainter(data: data, color: color),
      child: const SizedBox.expand(),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<int> data;
  final Color color;

  _SparklinePainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    final maxVal = data.reduce(math.max).toDouble().clamp(1.0, double.infinity);

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withOpacity(0.3), color.withOpacity(0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();

    for (int i = 0; i < data.length; i++) {
      final x = i * size.width / (data.length - 1);
      final y = size.height - (data[i] / maxVal) * (size.height * 0.85) - 6;
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        final prevX = (i - 1) * size.width / (data.length - 1);
        final prevY = size.height - (data[i - 1] / maxVal) * (size.height * 0.85) - 6;
        final cpX = (prevX + x) / 2;
        path.cubicTo(cpX, prevY, cpX, y, x, y);
        fillPath.cubicTo(cpX, prevY, cpX, y, x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);

    // Draw dots
    final dotPaint = Paint()..color = color..style = PaintingStyle.fill;
    for (int i = 0; i < data.length; i++) {
      final x = i * size.width / (data.length - 1);
      final y = size.height - (data[i] / maxVal) * (size.height * 0.85) - 6;
      canvas.drawCircle(Offset(x, y), 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_SparklinePainter old) => old.data != data;
}

class _CircularGauge extends StatelessWidget {
  final double value; // 0.0 - 1.0
  final String label;
  final String sublabel;
  final Color color;

  const _CircularGauge({
    required this.value,
    required this.label,
    required this.sublabel,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GaugePainter(value: value, color: color),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(sublabel, style: const TextStyle(color: Colors.white38, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double value;
  final Color color;

  _GaugePainter({required this.value, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    const startAngle = math.pi * 0.75;
    const sweepTotal = math.pi * 1.5;

    final bgPaint = Paint()
      ..color = Colors.white10
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fgPaint = Paint()
      ..shader = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepTotal * value,
        colors: [color.withOpacity(0.6), color],
        tileMode: TileMode.clamp,
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepTotal,
      false,
      bgPaint,
    );
    if (value > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepTotal * value,
        false,
        fgPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value;
}
