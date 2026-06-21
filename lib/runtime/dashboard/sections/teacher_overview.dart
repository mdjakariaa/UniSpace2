part of 'package:unispace/app/unispace_runtime.dart';

mixin _TeacherOverviewSection on _DashboardStateBase {
  bool _isExcludedNextClassStatus(String status) {
    return const {'cancelled', 'completed', 'released', 'rejected'}
        .contains(status.toLowerCase().trim());
  }

  _TeacherNextClassSlot? _nextTeacherRoomSlot() {
    final now = DateTime.now();
    final today = _dateOnly(now);
    final candidates = <_TeacherNextClassSlot>[];

    for (final schedule in _weeklySchedules) {
      if (schedule.status != 'active') continue;

      final occurrenceDate = _nextActiveOccurrenceForSchedule(schedule);
      final displayStatus = _displayStatusForSchedule(
        schedule,
        occurrenceDate: occurrenceDate,
      );
      if (_isExcludedNextClassStatus(displayStatus)) continue;

      final endDateTime = _scheduleOccurrenceEnd(schedule, occurrenceDate);
      if (!now.isBefore(endDateTime)) continue;

      final startDateTime = _scheduleDateTime(
        occurrenceDate,
        schedule.startTime,
      );
      candidates.add(
        _TeacherNextClassSlot(
          roomName: schedule.roomName,
          roomLocation: schedule.roomLocation,
          occurrenceDate: occurrenceDate,
          startDateTime: startDateTime,
          scheduleLabel:
              'Every ${schedule.dayName} (Next: ${_dateDisplay(_isoDate(occurrenceDate))})',
          timeSlot: schedule.timeSlot,
          status: displayStatus,
          sourceLabel: 'Weekly Schedule',
          weeklySchedule: schedule,
        ),
      );
    }

    for (final booking in _bookings) {
      if (!booking.isTeacherRoomBooking) continue;
      if (_isExcludedNextClassStatus(booking.status)) continue;

      final bookingDate = DateTime.tryParse(booking.date);
      if (bookingDate == null) continue;

      final occurrenceDate = _dateOnly(bookingDate);
      final startFallback = _parseScheduleTime(booking.startTime);
      final endDateTime = _scheduleDateTime(
        occurrenceDate,
        booking.endTime,
        fallback: startFallback,
        fallbackHourOffset: 1,
      );
      if (!now.isBefore(endDateTime)) continue;

      final startDateTime = _scheduleDateTime(
        occurrenceDate,
        booking.startTime,
      );
      candidates.add(
        _TeacherNextClassSlot(
          roomName: booking.roomName,
          roomLocation: booking.roomLocation,
          occurrenceDate: occurrenceDate,
          startDateTime: startDateTime,
          scheduleLabel: _dateDisplay(_isoDate(occurrenceDate)),
          timeSlot: booking.timeRange,
          status: booking.status,
          sourceLabel: 'Teacher Booking',
        ),
      );
    }

    if (candidates.isEmpty) return null;

    candidates.sort((a, b) {
      final aIsToday = _dateOnly(a.occurrenceDate).isAtSameMomentAs(today);
      final bIsToday = _dateOnly(b.occurrenceDate).isAtSameMomentAs(today);
      if (aIsToday != bIsToday) return aIsToday ? -1 : 1;

      final startCmp = a.startDateTime.compareTo(b.startDateTime);
      if (startCmp != 0) return startCmp;

      return a.roomName.compareTo(b.roomName);
    });
    return candidates.first;
  }

  Widget _teacherDashboard() {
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
    final teacherName = widget.user.fullName.split(' ').first;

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

    final nextClass = _nextTeacherRoomSlot();
    final activeAssigned = _weeklySchedules
        .where(
          (s) =>
              _displayStatusForSchedule(
                s,
                occurrenceDate: _statusDateForSchedule(
                  s,
                  useTeacherDateFilter: false,
                ),
              ) ==
              'active',
        )
        .length;

    // Upcoming events preview (next 2 events)
    final upcomingEvents = _events.where((e) {
      final eDate = DateTime.tryParse(e.date);
      if (eDate == null) return false;
      return !eDate.isBefore(DateTime(now.year, now.month, now.day));
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Greeting Header ──────────────────────────────────────────
        Container(
          margin: const EdgeInsets.only(bottom: 24),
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
                        color: AppPalette.accent3,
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
                            text: teacherName,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppPalette.text,
                            ),
                          ),
                          const TextSpan(
                            text: ' 👨‍🏫',
                            style: TextStyle(fontSize: 22),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Welcome to your UniSpace teacher dashboard.',
                      style: _body(size: 13, color: AppPalette.text2),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _dashboardStatBadge('🏫 $activeAssigned Active Rooms'),
                      ],
                    ),
                  ],
                ),
              ),
              // Live updates indicator
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppPalette.accent3.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppPalette.accent3.withOpacity(0.25),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppPalette.accent3,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Live updates',
                      style: _body(
                        size: 11,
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

        // ── Quick Action Cards ─────────────────────────────────────────
        Text(
          'QUICK ACTIONS',
          style: _body(
            size: 11,
            color: AppPalette.text3,
            weight: FontWeight.w800,
          ).copyWith(letterSpacing: 1.4),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _quickActionCard(
                icon: Icons.meeting_room_rounded,
                label: 'Assigned Rooms',
                color: AppPalette.accent,
                onTap: () => _navigate('teacher-assigned-rooms'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _quickActionCard(
                icon: Icons.event_rounded,
                label: 'University Events',
                color: AppPalette.accent2,
                onTap: () => _navigate('teacher-events'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),

        // ── Next Class Section ────────────────────────────────────────
        Text(
          'NEXT CLASS SCHEDULE',
          style: _body(
            size: 11,
            color: AppPalette.text3,
            weight: FontWeight.w800,
          ).copyWith(letterSpacing: 1.4),
        ),
        const SizedBox(height: 12),
        if (nextClass == null)
          _SurfaceCard(
            padding: const EdgeInsets.all(24),
            borderColor: AppPalette.border,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('📅', style: TextStyle(fontSize: 32)),
                  const SizedBox(height: 10),
                  Text(
                    'No upcoming classes',
                    style: _body(size: 15, weight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'You have no upcoming room slots.',
                    style: _body(size: 12, color: AppPalette.text2),
                  ),
                ],
              ),
            ),
          )
        else
          _teacherNextClassCard(nextClass),

        const SizedBox(height: 28),

        // ── Upcoming University Events Card ───────────────────────────
        Text(
          'UPCOMING UNIVERSITY EVENTS',
          style: _body(
            size: 11,
            color: AppPalette.text3,
            weight: FontWeight.w800,
          ).copyWith(letterSpacing: 1.4),
        ),
        const SizedBox(height: 12),
        _teacherDashboardEventsCard(upcomingEvents),
      ],
    );
  }

  Widget _dashboardStatBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppPalette.surface2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.border),
      ),
      child: Text(
        text,
        style: _body(
          size: 11,
          color: AppPalette.text2,
          weight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _teacherNextClassCard(_TeacherNextClassSlot slot) {
    final weeklySchedule = slot.weeklySchedule;
    final hasPendingSkip = slot.status == 'cancellation_pending';
    final cancellable = weeklySchedule != null && slot.status == 'active';
    final inactiveText = hasPendingSkip
        ? (weeklySchedule == null
              ? 'Cancellation pending'
              : 'Skipped for this date')
        : (weeklySchedule == null ? 'Active booking' : 'Active assignment');
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppPalette.accent.withOpacity(0.18),
            AppPalette.accent2.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppPalette.accent.withOpacity(0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppPalette.accent.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: AppPalette.mainGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text('🏫', style: TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slot.roomName,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppPalette.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '📍 ${slot.roomLocation}',
                      style: _body(size: 13, color: AppPalette.text2),
                    ),
                  ],
                ),
              ),
              _statusFromText(slot.status),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppPalette.surface.withOpacity(0.6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppPalette.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _nextClassInfoItem(
                    Icons.calendar_today_outlined,
                    slot.scheduleLabel,
                  ),
                ),
                Container(
                  width: 1,
                  height: 20,
                  color: AppPalette.border,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                ),
                Expanded(
                  child: _nextClassInfoItem(
                    Icons.schedule_outlined,
                    slot.timeSlot,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '🧰 ${slot.sourceLabel}',
                style: _body(size: 11, color: AppPalette.text3),
              ),
              cancellable
                  ? _actionButton(
                      'Request Skip',
                      AppPalette.warn,
                      () => _showTeacherSkipDialog(weeklySchedule!),
                    )
                  : Text(
                      inactiveText,
                      style: _body(
                        size: 12,
                        color: hasPendingSkip
                            ? AppPalette.warn
                            : AppPalette.accent3,
                        weight: FontWeight.bold,
                      ),
                    ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _nextClassInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppPalette.accent),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: _body(size: 12, color: AppPalette.text),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _teacherDashboardEventsCard(List<EventInfo> events) {
    return _SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.campaign_outlined,
                    color: AppPalette.accent2,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Upcoming University Events',
                    style: _body(size: 15, weight: FontWeight.bold),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => _navigate('teacher-events'),
                child: Text(
                  'View All',
                  style: _body(
                    size: 12,
                    color: AppPalette.accent2,
                    weight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const Divider(color: AppPalette.border, height: 16),
          if (events.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No university events scheduled',
                  style: _body(size: 13, color: AppPalette.text3),
                ),
              ),
            )
          else
            Column(
              children: events.take(2).map((event) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppPalette.accent2.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.event_note_rounded,
                          color: AppPalette.accent2,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.name,
                              style: _body(size: 13, weight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${event.displayDate} • ${event.place}',
                              style: _body(size: 11, color: AppPalette.text2),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  List<_TeacherAssignedRoomItem> _filteredTeacherAssignedRoomItems() {
    final items = <_TeacherAssignedRoomItem>[
      ..._weeklySchedules.map(_TeacherAssignedRoomItem.schedule),
      ..._bookings
          .where(
            (booking) =>
                booking.isTeacherRoomBooking &&
                booking.bookedByAdminId == null &&
                (booking.userId == widget.user.id ||
                    booking.teacherId == widget.user.id),
          )
          .map(_TeacherAssignedRoomItem.booking),
    ];

    return items.where((item) {
      if (!_matchesTeacherAssignedBuildingFilter(item)) return false;
      if (!_matchesTeacherAssignedDateFilter(item)) return false;
      return _matchesTeacherAssignedStatusFilter(item);
    }).toList();
  }

  bool _matchesTeacherAssignedBuildingFilter(_TeacherAssignedRoomItem item) {
    if (_teacherBuildingFilter == 'All') return true;

    final location =
        item.schedule?.roomLocation ?? item.booking?.roomLocation ?? '';
    final building =
        item.booking?.roomBuilding ?? item.schedule?.roomLocation ?? location;
    final query = _teacherBuildingFilter.toLowerCase().trim();
    final haystack = '$location $building'.toLowerCase();

    if (query == 'other') {
      return !haystack.contains('rkb') && !haystack.contains('rab');
    }
    return haystack.contains(query);
  }

  bool _matchesTeacherAssignedDateFilter(_TeacherAssignedRoomItem item) {
    final filterDate = _teacherDateFilter;
    if (filterDate == null) return true;

    final schedule = item.schedule;
    if (schedule != null) {
      return schedule.dayOfWeek == filterDate.weekday % 7;
    }

    final bookingDate = DateTime.tryParse(item.booking?.date ?? '');
    if (bookingDate == null) return false;
    return _dateOnly(bookingDate) == _dateOnly(filterDate);
  }

  bool _matchesTeacherAssignedStatusFilter(_TeacherAssignedRoomItem item) {
    switch (_teacherStatusFilter) {
      case 'All':
        return true;
      case 'My Bookings':
        return item.isDirectBooking;
      case 'Cancelled':
        final schedule = item.schedule;
        if (schedule != null) {
          return _displayStatusForSchedule(schedule).toLowerCase() ==
              'cancelled';
        }
        final booking = item.booking;
        return booking != null && _bookingIsCancelled(booking);
      case 'Active':
        final schedule = item.schedule;
        return schedule != null &&
            _displayStatusForSchedule(schedule).toLowerCase() == 'active';
      default:
        final schedule = item.schedule;
        return schedule != null &&
            _displayStatusForSchedule(schedule).toLowerCase() ==
                _teacherStatusFilter.toLowerCase();
    }
  }
}
