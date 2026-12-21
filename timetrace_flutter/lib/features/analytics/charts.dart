import 'package:flutter/material.dart';

import '../../models/tracked_time.dart';
import '../goals/goal_provider.dart';
import 'analytics_service.dart';

// El colors elly hanesta5demha fel dashboard

const indigo = Color(0xff4655ca);
const teal = Color(0xff007c70);

const palette = [
  indigo,
  teal,
  Color(0xffcb612d),
  Color(0xff9444ac),
  Color(0xff2670a0),
];

// Hena 3amelna card wa7da n2dar nesta5demha
// aktar mn mara badal ma nekrar nafs el design

Widget panel(String title, List<Widget> children) {
  return Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xff19254a),
          ),
        ),
        const SizedBox(height: 14),
        ...children,
      ],
    ),
  );
}

// El meter da hanesta5demo fel categories
// wel goals wel comparison

Widget meter(
  String name,
  String value,
  double fraction,
  Color color,
) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          children: [
            Text(name),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: fraction,
          color: color,
          backgroundColor: const Color(0xffedf0fa),
          minHeight: 9,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    ),
  );
}

// Hena han3red kol category
// wel wa2t beta3ha w nesbetha mn el total

Widget categoryChart(
  AnalyticsSummary summary,
  GoalProvider provider,
) {
  final rows = summary.byCategory.entries.toList();

  // Bnrateb el categories mn el aktar lel a2al
  rows.sort((a, b) => b.value.compareTo(a.value));

  final children = <Widget>[];

  int i = 0;

  for (final row in rows) {
    String name = 'Uncategorized';

    if (row.key != null) {
      name = provider.categoryName(row.key);
    }

    final share = summary.share(row.key);

    final percent = (share * 100).toStringAsFixed(2);

    children.add(
      meter(
        name,
        '${durationText(row.value)} · $percent%',
        share,
        palette[i % palette.length],
      ),
    );

    i++;
  }

  return panel(
    'Category distribution',
    [
      ...children.take(4),

      // Kol widget leha key mokhtalef
      // 3ashan el scroll mayetla5batsh ma3 el expansion
      if (children.length > 4)
        ExpansionTile(
          key: const PageStorageKey<String>(
            'categoryExpansion',
          ),
          title: Text(
            'More categories (${children.length - 4})',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4F46E5),
            ),
          ),
          tilePadding: EdgeInsets.zero,
          childrenPadding: EdgeInsets.zero,
          iconColor: const Color(0xFF4F46E5),
          collapsedIconColor: const Color(0xFF4F46E5),
          shape: const Border(),
          collapsedShape: const Border(),
          children: children.skip(4).toList(),
        ),
    ],
  );
}

// Hena bn3mel el bar chart beta3 el wa2t

Widget timeChart(List<TimeBar> bars, bool daily) {
  int peak = 1;

  // Bnshof anhy bar 3ando akbar duration
  // 3ashan ne7seb tool ba2y el bars 3ala asaso

  for (final bar in bars) {
    if (bar.seconds > peak) {
      peak = bar.seconds;
    }
  }

  final columns = <Widget>[];

  for (final bar in bars) {
    final date = bar.start;

    String label = '${date.day}/${date.month}';

    // Law daily han3red el sa3a badal el date

    if (daily) {
      label = '${date.hour}:00';
    } else if (bar.end.difference(date).inHours > 25) {
      // Law el bar bymasel aktar mn youm
      // han3red awel w a5er youm

      final last = bar.end.subtract(
        const Duration(seconds: 1),
      );

      label += '–${last.day}/${last.month}';
    }

    columns.add(
      SizedBox(
        width: 72,
        child: Column(
          children: [
            // El duration fo2 kol bar
            Text(
              durationText(bar.seconds),
              style: const TextStyle(
                fontSize: 11,
              ),
            ),

            const SizedBox(height: 5),

            // Tool el bar 3ala 7asab el duration
            Container(
              width: 26,
              height: 108 * bar.seconds / peak,
              decoration: BoxDecoration(
                color: indigo,
                borderRadius: BorderRadius.circular(5),
              ),
            ),

            const Divider(height: 6),

            // El date aw el sa3a ta7t el bar
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  return panel(
    daily ? 'Time by hour' : 'Time by date',
    [
      const Text(
        'Swipe across to see each interval.',
      ),

      const SizedBox(height: 12),

      // Hena 5alena el chart scrollable
      // 3ashan law fe bars kteer
      SingleChildScrollView(
        key: const PageStorageKey<String>('timeChartScroll'),
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: columns,
        ),
      ),
    ],
  );
}
