import 'package:flutter/material.dart';
import 'theme.dart';

/// One column of the sales chart.
class ChartPoint {
  final String label;
  final num value;
  final String? note;
  const ChartPoint(this.label, this.value, {this.note});
}

const _monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "2026-11" -> "Nov"
String monthShort(String ym) {
  final p = ym.split('-');
  final m = p.length > 1 ? int.tryParse(p[1]) ?? 1 : 1;
  return _monthNames[(m - 1).clamp(0, 11)];
}

/// Month key ("2026-11") for k months before the current month.
String ymMonthsAgo(int k) {
  final n = DateTime.now();
  final d = DateTime(n.year, n.month - k, 1);
  return '${d.year}-${d.month.toString().padLeft(2, '0')}';
}

/// 1,250,000 -> "1.25M" ; 850000 -> "850K" ; 4200 -> "4.2K"
String compactNum(num v) {
  final a = v.abs();
  String trim(double d) {
    final s = d.toStringAsFixed(d >= 100 ? 0 : (d >= 10 ? 1 : 2));
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  if (a >= 1000000) return '${v < 0 ? '-' : ''}${trim(a / 1000000)}M';
  if (a >= 1000) return '${v < 0 ? '-' : ''}${trim(a / 1000)}K';
  return v.toStringAsFixed(0);
}

/// Small pill showing a percentage change.
class TrendChip extends StatelessWidget {
  final num? pct;
  final String emptyLabel;
  const TrendChip(this.pct, {super.key, this.emptyLabel = 'no previous month'});
  @override
  Widget build(BuildContext context) {
    final p = pct;
    if (p == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: const Color(0xFFF1F5F8), borderRadius: BorderRadius.circular(20)),
        child: Text(emptyLabel, style: const TextStyle(color: muted, fontSize: 11.5)),
      );
    }
    final up = p >= 0;
    final c = up ? const Color(0xFF1E9E5A) : const Color(0xFFD93F3F);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: c.withAlpha(24), borderRadius: BorderRadius.circular(20), border: Border.all(color: c.withAlpha(46))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(up ? Icons.trending_up_rounded : Icons.trending_down_rounded, size: 14, color: c),
        const SizedBox(width: 5),
        Text('${up ? '+' : ''}${p.toStringAsFixed(1)}%', style: TextStyle(color: c, fontSize: 11.5, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

/// Animated column chart: one bar per month, gradient fill, hover bubble,
/// grid lines and a highlighted best month. Pure Flutter, no extra packages.
class SalesBarChart extends StatefulWidget {
  final List<ChartPoint> points;
  final double height;
  final String unit;
  final int highlightIndex;
  const SalesBarChart({
    super.key,
    required this.points,
    this.height = 230,
    this.unit = 'EGP',
    this.highlightIndex = -1,
  });
  @override
  State<SalesBarChart> createState() => _SalesBarChartState();
}

class _SalesBarChartState extends State<SalesBarChart> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 950));
  int _hover = -1;

  @override
  void initState() {
    super.initState();
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pts = widget.points;
    if (pts.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.insert_chart_outlined_rounded, size: 34, color: muted.withAlpha(120)),
            const SizedBox(height: 8),
            const Text('No monthly sales yet', style: TextStyle(color: muted, fontSize: 13)),
          ]),
        ),
      );
    }

    final maxV = pts.map((p) => p.value.toDouble()).fold<double>(0, (a, b) => b > a ? b : a);
    final top = maxV <= 0 ? 1.0 : maxV;
    final best = widget.highlightIndex >= 0
        ? widget.highlightIndex
        : pts.indexOf(pts.reduce((a, b) => b.value >= a.value ? b : a));

    const axisW = 54.0;
    const bubbleH = 30.0;
    const labelH = 22.0;
    final plotH = (widget.height - bubbleH - labelH).clamp(40.0, 2000.0);

    return SizedBox(
      height: widget.height,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: axisW,
          height: plotH + bubbleH,
          child: Padding(
            padding: const EdgeInsets.only(top: bubbleH, bottom: 0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i <= 4; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Text(compactNum(top * (4 - i) / 4), style: const TextStyle(color: muted, fontSize: 10.5)),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Column(children: [
            SizedBox(
              height: plotH + bubbleH,
              child: Stack(children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: bubbleH,
                  height: plotH,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [for (var i = 0; i <= 4; i++) Container(height: 1, color: hairline)],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: bubbleH + plotH,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < pts.length; i++)
                        Expanded(child: _bar(i, pts[i], plotH, bubbleH, top, best, pts.length <= 8)),
                    ],
                  ),
                ),
              ]),
            ),
            SizedBox(
              height: labelH,
              child: Row(
                children: [
                  for (final p in pts)
                    Expanded(
                      child: Center(
                        child: Text(p.label,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            style: TextStyle(
                                color: muted,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                ],
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _bar(int i, ChartPoint p, double plotH, double bubbleH, double top, int best, bool showLabels) {
    final anim = CurvedAnimation(
      parent: _c,
      curve: Interval((i * 0.6) / (widget.points.length * 1.6), 1.0, curve: Curves.easeOutCubic),
    );
    final ratio = (p.value / top).clamp(0.0, 1.0).toDouble();
    final isBest = i == best && p.value > 0;
    final hovered = _hover == i;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = i),
      onExit: (_) => setState(() => _hover = -1),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            height: bubbleH,
            child: Center(
              child: hovered
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: navy,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [BoxShadow(color: navy.withAlpha(50), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Text('${compactNum(p.value)} ${widget.unit}',
                          style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600)),
                    )
                  : Text(showLabels ? compactNum(p.value) : '',
                      style: TextStyle(color: isBest ? const Color(0xFF9A7420) : muted, fontSize: 10.5, fontWeight: FontWeight.w700)),
            ),
          ),
          Expanded(
            child: LayoutBuilder(builder: (c, box) {
              final avail = box.maxHeight;
              return AnimatedBuilder(
                animation: anim,
                builder: (c, _) {
                  final h = (avail * ratio * anim.value).clamp(0.0, avail);
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      height: h,
                      width: showLabels ? 46 : null,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        gradient: isBest
                            ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [gold, Color(0xFFB8862F)])
                            : LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: hovered
                                    ? [const Color(0xFF2FD6B8), tealDark]
                                    : [teal, tealDark]),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(3)),
                        boxShadow: [
                          BoxShadow(
                            color: (isBest ? gold : teal).withAlpha(hovered ? 60 : 26),
                            blurRadius: hovered ? 16 : 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

/// Card wrapper used by the Finance and Sales report pages.
class SalesChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<ChartPoint> points;
  final num? changePct;
  final double height;
  const SalesChartCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.points,
    this.changePct,
    this.height = 240,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(gradient: brandGradient, borderRadius: BorderRadius.circular(11)),
              child: const Icon(Icons.show_chart_rounded, color: Colors.white, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: ink)),
                Text(subtitle, style: const TextStyle(color: muted, fontSize: 12)),
              ]),
            ),
            if (changePct != null || points.isNotEmpty) TrendChip(changePct),
          ]),
          const SizedBox(height: 16),
          SalesBarChart(points: points, height: height),
        ]),
      ),
    );
  }
}
