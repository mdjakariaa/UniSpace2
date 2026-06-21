part of 'package:unispace/app/unispace_runtime.dart';

mixin _DashboardVisualsSection on _DashboardStateBase {
  Widget _hero({
    required String label,
    required String title,
    required String subtitle,
    required List<(String, String, Color)> stats,
    Color accent = AppPalette.accent,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 32),
      margin: const EdgeInsets.only(bottom: 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withOpacity(0.12),
            AppPalette.accent2.withOpacity(0.10),
            AppPalette.accent3.withOpacity(0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withOpacity(0.20)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -80,
            top: -80,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppPalette.accent2.withOpacity(0.16),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: _body(
                  size: 12,
                  color: accent,
                  weight: FontWeight.w700,
                ).copyWith(letterSpacing: 1.5),
              ),
              const SizedBox(height: 10),
              _heading(title, size: 28),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Text(
                  subtitle,
                  style: _body(size: 14, color: AppPalette.text2, height: 1.6),
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 28,
                runSpacing: 16,
                children: stats
                    .map(
                      (s) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.$1,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: s.$3,
                            ),
                          ),
                          Text(
                            s.$2,
                            style: _body(size: 12, color: AppPalette.text2),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statGrid(List<Widget> cards) => _responsiveGrid(
    minTileWidth: 220,
    aspectRatio: 1.55,
    children: cards,
    bottom: 28,
  );

  Widget _statCard(
    String icon,
    String value,
    String label,
    String change,
    Color color, {
    bool down = false,
  }) => _SurfaceCard(
    padding: const EdgeInsets.all(20),
    child: Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, down ? AppPalette.danger : AppPalette.accent2],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 12),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppPalette.text,
                height: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(label, style: _body(size: 12, color: AppPalette.text2)),
            if (change.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                change,
                style: _body(
                  size: 11,
                  color: down ? AppPalette.danger : AppPalette.accent3,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ],
    ),
  );

  Widget _barChart() {
    final days = List.generate(
      7,
      (i) => DateTime.now().subtract(Duration(days: 6 - i)),
    );
    final todayStr = _isoDate(DateTime.now());
    final data = LinkedHashMap<String, (double, bool)>.fromEntries(
      days.map((d) {
        final count = _bookings
            .where((b) => b.date == _isoDate(d))
            .length
            .toDouble();
        final isToday = _isoDate(d) == todayStr;
        return MapEntry(_weekday(d), (count, isToday));
      }),
    );
    final maxVal = data.values.map((v) => v.$1).fold<double>(1, math.max);
    final totalWeek = data.values.fold<int>(0, (s, v) => s + v.$1.toInt());

    return _SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppPalette.accent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.bar_chart_rounded,
                        color: AppPalette.accent,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Bookings This Week',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppPalette.text,
                          height: 1.18,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppPalette.accent.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppPalette.accent.withOpacity(0.20),
                  ),
                ),
                child: Text(
                  '$totalWeek total',
                  style: _body(
                    size: 11,
                    color: AppPalette.accent,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 155,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: data.entries.map((entry) {
                final count = entry.value.$1;
                final isToday = entry.value.$2;
                final barHeight = 20 + (count / maxVal) * 82;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Value label
                        if (count > 0)
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              count.toInt().toString(),
                              style: _body(
                                size: 10,
                                color: isToday
                                    ? AppPalette.accent
                                    : AppPalette.text2,
                                weight: isToday
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                          )
                        else
                          const SizedBox(height: 14),
                        const SizedBox(height: 4),
                        // Bar
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.easeOutCubic,
                          height: barHeight,
                          decoration: BoxDecoration(
                            gradient: isToday
                                ? const LinearGradient(
                                    colors: [
                                      AppPalette.accent,
                                      AppPalette.accent2,
                                    ],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  )
                                : LinearGradient(
                                    colors: [
                                      AppPalette.accent.withOpacity(0.30),
                                      AppPalette.accent2.withOpacity(0.55),
                                    ],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  ),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6),
                            ),
                            boxShadow: isToday
                                ? [
                                    BoxShadow(
                                      color: AppPalette.accent.withOpacity(
                                        0.35,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, -3),
                                    ),
                                  ]
                                : [],
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Day label
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            entry.key,
                            style: _body(
                              size: 10,
                              color: isToday
                                  ? AppPalette.accent
                                  : AppPalette.text3,
                              weight: isToday
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        if (isToday)
                          Container(
                            width: 4,
                            height: 4,
                            margin: const EdgeInsets.only(top: 3),
                            decoration: const BoxDecoration(
                              color: AppPalette.accent,
                              shape: BoxShape.circle,
                            ),
                          )
                        else
                          const SizedBox(height: 7),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legend(Color color, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: _body(size: 12, color: AppPalette.text2)),
      ],
    ),
  );
}
