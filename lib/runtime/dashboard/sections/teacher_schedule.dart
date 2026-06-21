part of 'package:unispace/app/unispace_runtime.dart';

mixin _TeacherScheduleSection on _DashboardStateBase {
  Widget _teacherEventsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'University Events 📅',
          'View upcoming programmes, guest lectures, workshops, and other events.',
        ),
        _events.isEmpty
            ? _emptyState(
                'No events scheduled',
                'Check back later for upcoming university programmes and events.',
              )
            : ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _events.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final event = _events[index];
                  return _teacherEventCard(event);
                },
              ),
      ],
    );
  }

  Widget _teacherEventCard(EventInfo event) {
    return _SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  event.name,
                  style: _body(
                    size: 16,
                    weight: FontWeight.bold,
                    color: AppPalette.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppPalette.accent2.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppPalette.accent2.withOpacity(0.30),
                  ),
                ),
                child: Text(
                  'Programme',
                  style: _body(
                    size: 11,
                    color: AppPalette.accent2,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (event.description.isNotEmpty) ...[
            Text(
              event.description,
              style: _body(size: 12, color: AppPalette.text2),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
          _eventDetailRow(Icons.calendar_today_outlined, event.displayDate),
          const SizedBox(height: 6),
          _eventDetailRow(Icons.place_outlined, event.place),
          const SizedBox(height: 6),
          _eventDetailRow(Icons.schedule_outlined, event.duration),
          if (event.guests.isNotEmpty) ...[
            const SizedBox(height: 6),
            _eventDetailRow(Icons.people_outline_rounded, event.guests),
          ],
        ],
      ),
    );
  }

  Widget _studentEventsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'University Events 📅',
          'View upcoming programmes, guest lectures, workshops, and other events.',
        ),
        _events.isEmpty
            ? _emptyState(
                'No events scheduled',
                'Check back later for upcoming university programmes and events.',
              )
            : ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _events.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final event = _events[index];
                  return _studentEventCard(event);
                },
              ),
      ],
    );
  }

  Widget _studentEventCard(EventInfo event) {
    return _SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  event.name,
                  style: _body(
                    size: 16,
                    weight: FontWeight.bold,
                    color: AppPalette.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppPalette.accent2.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppPalette.accent2.withOpacity(0.30),
                  ),
                ),
                child: Text(
                  'Programme',
                  style: _body(
                    size: 11,
                    color: AppPalette.accent2,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (event.description.isNotEmpty) ...[
            Text(
              event.description,
              style: _body(size: 12, color: AppPalette.text2),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
          _eventDetailRow(Icons.calendar_today_outlined, event.displayDate),
          const SizedBox(height: 6),
          _eventDetailRow(Icons.place_outlined, event.place),
          const SizedBox(height: 6),
          _eventDetailRow(Icons.schedule_outlined, event.duration),
          if (event.guests.isNotEmpty) ...[
            const SizedBox(height: 6),
            _eventDetailRow(Icons.people_outline_rounded, event.guests),
          ],
        ],
      ),
    );
  }

  Widget _teacherBookings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'Booking Management',
          'View your admin-assigned weekly schedules and cancel single-week slots directly',
        ),
        _weeklySchedules.isEmpty
            ? _emptyState(
                'No assigned weekly schedules found',
                'Admin-assigned teacher weekly schedules will appear here.',
              )
            : _weeklyScheduleTable(_weeklySchedules, teacherActions: true),
      ],
    );
  }

  Widget _teacherCancelRequests() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'Skip Requests History',
          'Track single-week skip requests submitted to Admin for approval',
        ),
        _scheduleExceptions.isEmpty
            ? _emptyState(
                'No skip requests submitted',
                'Submit a skip request from Booking Management.',
              )
            : Column(
                children: _scheduleExceptions
                    .map(_exceptionCancelItem)
                    .toList(),
              ),
      ],
    );
  }

  Widget _weeklyScheduleTable(
    List<WeeklyScheduleInfo> schedules, {
    required bool teacherActions,
  }) {
    return _tableCard(
      headers: const [
        'Room',
        'Weekly Schedule',
        'Next Occurrence',
        'Status',
        'Action',
      ],
      flexes: const [2, 2, 2, 1, 1],
      rows: schedules.map((s) {
        final occurrenceDate = teacherActions
            ? _nextActiveOccurrenceForSchedule(s)
            : _statusDateForSchedule(s);
        final nextOccurrenceDisplay = _dateDisplay(_isoDate(occurrenceDate));
        final displayStatus = _displayStatusForSchedule(
          s,
          occurrenceDate: occurrenceDate,
        );
        final hasPendingSkip = displayStatus == 'cancellation_pending';

        return [
          _twoLine(s.roomName, s.roomLocation),
          _twoLine('Every ${s.dayName}', s.timeSlot),
          _plain(nextOccurrenceDisplay),
          _statusFromText(
            displayStatus,
            activeLabel: teacherActions ? 'Booked' : null,
          ),
          teacherActions
              ? (displayStatus == 'active'
                    ? _actionButton(
                        'Cancel Slot',
                        AppPalette.warn,
                        () => _showTeacherSkipDialog(s),
                      )
                    : _plain(hasPendingSkip ? 'Skip Pending' : '—'))
              : _plain('—'),
        ];
      }).toList(),
    );
  }

  Widget _exceptionCancelItem(ScheduleExceptionInfo exception) {
    final color = exception.status == 'approved'
        ? AppPalette.accent3
        : exception.status == 'rejected'
        ? AppPalette.danger
        : AppPalette.warn;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _SurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                exception.status == 'approved'
                    ? '✅'
                    : exception.status == 'rejected'
                    ? '❌'
                    : '🕐',
                style: const TextStyle(fontSize: 20),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${exception.roomName} — ${_dateDisplay(_isoDate(exception.createdAt))}',
                    style: _body(size: 14, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Every ${exception.dayName} (Skip Date: ${exception.skipDateDisplay}) • ${exception.timeSlot}',
                    style: _body(
                      size: 12,
                      color: AppPalette.accent3,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    exception.reason,
                    style: _body(size: 12, color: AppPalette.text2),
                  ),
                ],
              ),
            ),
            _statusPill(_statusLabel(exception.status), color),
          ],
        ),
      ),
    );
  }

  Future<void> _showTeacherSkipDialog(WeeklyScheduleInfo schedule) async {
    final controller = TextEditingController(
      text: 'Academic schedule changed / class skipped for this week.',
    );
    DateTime selectedSkipDate = _nextActiveOccurrenceForSchedule(schedule);

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          backgroundColor: AppPalette.surface,
          title: Text(
            'Cancel Weekly Slot',
            style: _body(size: 18, weight: FontWeight.w800),
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'This will cancel only the selected week\'s slot immediately. Future weeks remain scheduled.',
                  style: _body(
                    size: 13,
                    color: AppPalette.warn,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${schedule.roomName}\nEvery ${schedule.dayName} • ${schedule.timeSlot}\nLocation: ${schedule.roomLocation}',
                  style: _body(color: AppPalette.text2),
                ),
                const SizedBox(height: 14),
                _fieldLabel('Select Date to Skip'),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedSkipDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      selectableDayPredicate: (date) =>
                          date.weekday % 7 == schedule.dayOfWeek,
                      builder: (context, child) => Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: AppPalette.accent,
                            surface: AppPalette.surface,
                          ),
                        ),
                        child: child!,
                      ),
                    );
                    if (picked != null) {
                      setModalState(() {
                        selectedSkipDate = picked;
                      });
                    }
                  },
                  child: _fakeInput(
                    'Skip Date: ${_isoDate(selectedSkipDate)} (${schedule.dayName})',
                  ),
                ),
                const SizedBox(height: 14),
                _textInput(controller, 'Reason'),
              ],
            ),
          ),
          actions: [
            _outlineButton('Close', () => Navigator.pop(context)),
            _gradientButton('Cancel Slot', () {
              Navigator.pop(context);
              _runAction(
                () => _repo.submitSkipRequest(
                  scheduleId: schedule.id,
                  skipDate: selectedSkipDate,
                  reason: controller.text.trim(),
                ),
                'Slot cancelled. Admin has been notified.',
              );
            }),
          ],
        ),
      ),
    );
    controller.dispose();
  }
}
