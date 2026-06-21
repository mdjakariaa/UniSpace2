part of 'package:unispace/app/unispace_runtime.dart';

mixin _AdminOverviewSection on _DashboardStateBase {
  Widget _adminDashboard() {
    final now = DateTime.now();
    final hour = now.hour;
    String greeting;
    if (hour >= 5 && hour < 12) {
      greeting = 'Good morning';
    } else if (hour >= 12 && hour < 17) {
      greeting = 'Good afternoon';
    } else {
      greeting = 'Good evening';
    }
    final adminName = widget.user.fullName.split(' ').first;

    final weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final months = [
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
    final dateStr =
        '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}, ${now.year}';

    final bookingsToday = _bookings
        .where((b) => b.date == _isoDate(DateTime.now()))
        .length;
    final bookingsThisWeek =
        List.generate(
          7,
          (i) => DateTime.now().subtract(Duration(days: 6 - i)),
        ).fold<int>(
          0,
          (sum, d) =>
              sum + _bookings.where((b) => b.date == _isoDate(d)).length,
        );
    final activeUsers = _users.where((u) => u.status == 'active').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Greeting Header ──────────────────────────────────────────
        Container(
          margin: const EdgeInsets.only(bottom: 28),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateStr.toUpperCase(),
                      style: _body(
                        size: 11,
                        color: AppPalette.accent2,
                        weight: FontWeight.w800,
                      ).copyWith(letterSpacing: 1.2),
                    ),
                    const SizedBox(height: 6),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '$greeting, ',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 26,
                              fontWeight: FontWeight.w400,
                              color: AppPalette.text,
                            ),
                          ),
                          TextSpan(
                            text: adminName,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppPalette.text,
                            ),
                          ),
                          const TextSpan(
                            text: ' 🛠️',
                            style: TextStyle(fontSize: 22),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Here\'s your system overview for today.',
                      style: _body(size: 13, color: AppPalette.text2),
                    ),
                  ],
                ),
              ),
              // Live indicator badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppPalette.accent3.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: AppPalette.accent3.withOpacity(0.30),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppPalette.accent3,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'Live',
                      style: _body(
                        size: 12,
                        color: AppPalette.accent3,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── 4 Stat Cards ─────────────────────────────────────────────
        LayoutBuilder(
          builder: (ctx, c) {
            final cols = c.maxWidth > 700
                ? 4
                : c.maxWidth > 440
                ? 2
                : 1;
            return GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                mainAxisExtent: 144,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _adminStatCard(
                  icon: Icons.people_alt_rounded,
                  iconColor: AppPalette.accent2,
                  value: '${_users.length}',
                  label: 'Total Users',
                  sub: '$activeUsers active',
                  subColor: AppPalette.accent3,
                ),
                _adminStatCard(
                  icon: Icons.meeting_room_rounded,
                  iconColor: AppPalette.accent,
                  value: '${_rooms.length}',
                  label: 'Total Rooms',
                  sub: 'In system',
                  subColor: AppPalette.text2,
                ),
                _adminStatCard(
                  icon: Icons.today_rounded,
                  iconColor: AppPalette.accent3,
                  value: '$bookingsToday',
                  label: 'Bookings Today',
                  sub: '$bookingsThisWeek this week',
                  subColor: AppPalette.text2,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),

        // ── Quick Actions ─────────────────────────────────────────────
        Container(
          margin: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'QUICK ACTIONS',
                style: _body(
                  size: 11,
                  color: AppPalette.text3,
                  weight: FontWeight.w800,
                ).copyWith(letterSpacing: 1.4),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (ctx, c) {
                  final cols = c.maxWidth > 600 ? 4 : 2;
                  return GridView.count(
                    crossAxisCount: cols,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: c.maxWidth > 600 ? 2.6 : 2.2,
                    children: [
                      _quickActionCard(
                        icon: Icons.people_rounded,
                        label: 'User Management',
                        color: AppPalette.accent2,
                        onTap: () => _navigate('admin-users'),
                      ),
                      _quickActionCard(
                        icon: Icons.meeting_room_rounded,
                        label: 'Room Management',
                        color: AppPalette.accent,
                        onTap: () => _navigate('admin-rooms'),
                      ),
                      _quickActionCard(
                        icon: Icons.monitor_heart_rounded,
                        label: 'Booking Monitor',
                        color: AppPalette.accent,
                        onTap: () => _navigate('admin-monitor'),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),

        // ── Charts Row ───────────────────────────────────────────────
        LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth > 750;
            return wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _barChart()),
                    ],
                  )
                : Column(
                    children: [
                      _barChart(),
                    ],
                  );
          },
        ),
        const SizedBox(height: 24),

        // ── Recent Activity ──────────────────────────────────────────
        _adminRecentActivity(),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _adminStatCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    required String sub,
    required Color subColor,
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppPalette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlight ? iconColor.withOpacity(0.40) : AppPalette.border,
          width: highlight ? 1.4 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: highlight
                ? iconColor.withOpacity(0.08)
                : Colors.black.withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              if (highlight)
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: iconColor,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppPalette.text,
                      height: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: _body(size: 12, color: AppPalette.text2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  sub,
                  style: _body(
                    size: 11,
                    color: subColor,
                    weight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    String? badge,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppPalette.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.22)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: _body(size: 12, weight: FontWeight.w700),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badge,
                  style: _body(
                    size: 10,
                    color: Colors.white,
                    weight: FontWeight.w800,
                  ),
                ),
              ),
            ] else
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 12,
                color: AppPalette.text3,
              ),
          ],
        ),
      ),
    );
  }

  List<_AdminActivityItem> _adminActivityItems() {
    final items = <_AdminActivityItem>[];

    for (final booking in _bookings) {
      final bookingDate =
          DateTime.tryParse(booking.date) ??
          DateTime.fromMillisecondsSinceEpoch(0);
      items.add(
        _AdminActivityItem(
          title: booking.isTeacherRoomBooking
              ? 'Teacher booking: ${booking.userName}'
              : 'Seat booking: ${booking.userName}',
          subtitle:
              '${booking.roomName} - ${booking.displayDate} - ${booking.timeRange}',
          status: booking.status,
          initials: _initials(booking.userName),
          timestamp: _scheduleDateTime(bookingDate, booking.startTime),
        ),
      );
    }

    for (final schedule in _weeklySchedules) {
      items.add(
        _AdminActivityItem(
          title: 'Weekly schedule: ${schedule.teacherName}',
          subtitle:
              '${schedule.roomName} - Every ${schedule.dayName} - ${schedule.timeSlot}',
          status: schedule.status,
          initials: _initials(schedule.teacherName),
          timestamp: schedule.createdAt,
        ),
      );
    }

    for (final exception in _scheduleExceptions) {
      items.add(
        _AdminActivityItem(
          title: 'Skip request: ${exception.teacherName}',
          subtitle:
              '${exception.roomName} - ${exception.skipDateDisplay} - ${exception.timeSlot}',
          status: exception.status,
          initials: _initials(exception.teacherName),
          timestamp: exception.createdAt,
        ),
      );
    }

    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items.take(6).toList();
  }

  Color _activityStatusColor(String status) {
    if (status == 'cancelled' || status == 'rejected') {
      return AppPalette.danger;
    }
    if (status == 'pending' || status == 'cancellation_pending') {
      return AppPalette.warn;
    }
    if (status == 'approved' || status == 'completed' || status == 'released') {
      return AppPalette.accent;
    }
    return AppPalette.accent3;
  }

  Widget _adminRecentActivity() {
    final recent = _adminActivityItems();
    return _SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _heading('Recent Activity', size: 14),
              InkWell(
                onTap: () => _navigate('admin-monitor'),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Text(
                    'View all',
                    style: _body(
                      size: 12,
                      color: AppPalette.accent,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No recent activity yet',
                  style: _body(size: 13, color: AppPalette.text2),
                ),
              ),
            )
          else
            ...recent.asMap().entries.map((entry) {
              final index = entry.key;
              final activity = entry.value;
              final statusColor = _activityStatusColor(activity.status);
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  border: index < recent.length - 1
                      ? const Border(
                          bottom: BorderSide(color: AppPalette.border),
                        )
                      : null,
                ),
                child: Row(
                  children: [
                    _avatar(activity.initials, size: 34, radius: 9),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activity.title,
                            style: _body(size: 13, weight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            activity.subtitle,
                            style: _body(size: 11, color: AppPalette.text2),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _statusLabel(activity.status),
                        style: _body(
                          size: 10,
                          color: statusColor,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  // ignore: unused_element
  Widget _legacyAdminRecentActivity() {
    final recent = _bookings
        .where((b) => b.isTeacherRoomBooking)
        .take(6)
        .toList();
    return _SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _heading('🕐 Recent Activity', size: 14),
              InkWell(
                onTap: () => _navigate('admin-monitor'),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Text(
                    'View all →',
                    style: _body(
                      size: 12,
                      color: AppPalette.accent,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No teacher activity yet',
                  style: _body(size: 13, color: AppPalette.text2),
                ),
              ),
            )
          else
            ...recent.asMap().entries.map((e) {
              final i = e.key;
              final b = e.value;
              final isActive = b.status == 'active' || b.status == 'confirmed';
              final statusColor = isActive
                  ? AppPalette.accent3
                  : b.status == 'cancelled'
                  ? AppPalette.danger
                  : b.status == 'pending'
                  ? AppPalette.warn
                  : AppPalette.text2;
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  border: i < recent.length - 1
                      ? const Border(
                          bottom: BorderSide(color: AppPalette.border),
                        )
                      : null,
                ),
                child: Row(
                  children: [
                    _avatar(_initials(b.userName), size: 34, radius: 9),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.userName,
                            style: _body(size: 13, weight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${b.roomName} · ${b.displayDate}',
                            style: _body(size: 11, color: AppPalette.text2),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        b.status[0].toUpperCase() + b.status.substring(1),
                        style: _body(
                          size: 10,
                          color: statusColor,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
        ],
      ),
    );
  }
}
