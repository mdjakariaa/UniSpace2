part of 'package:unispace/app/unispace_runtime.dart';

mixin _DashboardCoreSection on _DashboardStateBase {
  RoomInfo? _roomById(String roomId) {
    for (final room in _rooms) {
      if (room.id == roomId) return room;
    }
    return null;
  }

  List<String> get _buildingFilterOptions {
    final values = SplayTreeSet<String>(
      (a, b) => a.toLowerCase().compareTo(b.toLowerCase()),
    );
    values.addAll(const ['RAB', 'RKB']);
    for (final room in _rooms) {
      final building = room.building.trim();
      if (building.isNotEmpty) values.add(building);
    }
    return values.toList();
  }

  bool _matchesBuildingFilter(String building, String filter) {
    if (filter == 'all') return true;
    final normalizedBuilding = building.toLowerCase().trim();
    final normalizedFilter = filter.toLowerCase().trim();
    if (normalizedBuilding == normalizedFilter) return true;
    return normalizedBuilding.contains(normalizedFilter);
  }

  DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  TimeOfDay? _parseScheduleTime(String value) {
    final text = value.trim().toUpperCase();
    if (text.isEmpty) return null;

    final match = RegExp(r'(\d{1,2})(?::(\d{2}))?').firstMatch(text);
    if (match == null) return null;

    var hour = int.tryParse(match.group(1) ?? '');
    final minute = int.tryParse(match.group(2) ?? '0') ?? 0;
    if (hour == null) return null;

    final hasAm = text.contains('AM');
    final hasPm = text.contains('PM');
    if (hasAm || hasPm) {
      hour = hour % 12;
      if (hasPm) hour += 12;
    }

    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  DateTime _scheduleDateTime(
    DateTime date,
    String time, {
    TimeOfDay? fallback,
    int fallbackHourOffset = 0,
  }) {
    final parsed = _parseScheduleTime(time);
    final effective =
        parsed ??
        (fallback == null
            ? const TimeOfDay(hour: 0, minute: 0)
            : TimeOfDay(
                hour: (fallback.hour + fallbackHourOffset).clamp(0, 23).toInt(),
                minute: fallback.minute,
              ));
    return DateTime(
      date.year,
      date.month,
      date.day,
      effective.hour,
      effective.minute,
    );
  }

  DateTime _scheduleOccurrenceEnd(WeeklyScheduleInfo schedule, DateTime date) {
    final end = _parseScheduleTime(schedule.endTime);
    if (end == null) {
      return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
    }
    return DateTime(date.year, date.month, date.day, end.hour, end.minute);
  }

  DateTime _nextOccurrenceForSchedule(
    WeeklyScheduleInfo schedule, {
    DateTime? from,
  }) {
    final now = from ?? DateTime.now();
    final today = _dateOnly(now);
    final todayDow = now.weekday % 7;
    final daysAhead = (schedule.dayOfWeek - todayDow + 7) % 7;
    var occurrence = today.add(Duration(days: daysAhead));

    if (daysAhead == 0) {
      final start = _parseScheduleTime(schedule.startTime);
      final end = _scheduleDateTime(
        occurrence,
        schedule.endTime,
        fallback: start,
        fallbackHourOffset: 1,
      );
      if (!now.isBefore(end)) {
        occurrence = occurrence.add(const Duration(days: 7));
      }
    }

    return occurrence;
  }

  ScheduleExceptionInfo? _scheduleExceptionForDate(
    WeeklyScheduleInfo schedule,
    DateTime date,
    String status,
  ) {
    final targetDate = _isoDate(date);
    for (final exception in _scheduleExceptions) {
      if (exception.scheduleId == schedule.id &&
          exception.skipDate == targetDate &&
          exception.status == status) {
        return exception;
      }
    }
    return null;
  }

  bool _scheduleExceptionStillApplies(
    WeeklyScheduleInfo schedule,
    ScheduleExceptionInfo exception, {
    DateTime? now,
  }) {
    final skipDate = DateTime.tryParse(exception.skipDate);
    if (skipDate == null) return false;
    final end = _scheduleOccurrenceEnd(schedule, skipDate);
    return (now ?? DateTime.now()).isBefore(end);
  }

  ScheduleExceptionInfo? _activeApprovedSkipException(
    WeeklyScheduleInfo schedule, {
    DateTime? now,
  }) {
    final currentTime = now ?? DateTime.now();
    final matches = _scheduleExceptions.where((exception) {
      return exception.scheduleId == schedule.id &&
          exception.status == 'approved' &&
          _scheduleExceptionStillApplies(schedule, exception, now: currentTime);
    }).toList();
    if (matches.isEmpty) return null;

    matches.sort((a, b) {
      final aDate = DateTime.tryParse(a.skipDate);
      final bDate = DateTime.tryParse(b.skipDate);
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return aDate.compareTo(bDate);
    });
    return matches.first;
  }

  DateTime _nextActiveOccurrenceForSchedule(WeeklyScheduleInfo schedule) {
    var occurrence = _nextOccurrenceForSchedule(schedule);
    for (var i = 0; i < 52; i++) {
      final approved = _scheduleExceptionForDate(
        schedule,
        occurrence,
        'approved',
      );
      if (approved == null ||
          !_scheduleExceptionStillApplies(schedule, approved)) {
        return occurrence;
      }
      occurrence = occurrence.add(const Duration(days: 7));
    }
    return occurrence;
  }

  DateTime _statusDateForSchedule(
    WeeklyScheduleInfo schedule, {
    bool useTeacherDateFilter = true,
  }) {
    if (useTeacherDateFilter && _teacherDateFilter != null) {
      return _dateOnly(_teacherDateFilter!);
    }

    final activeApprovedSkip = _activeApprovedSkipException(schedule);
    if (activeApprovedSkip != null) {
      final skipDate = DateTime.tryParse(activeApprovedSkip.skipDate);
      if (skipDate != null) return _dateOnly(skipDate);
    }

    return _nextOccurrenceForSchedule(schedule);
  }

  String _displayStatusForSchedule(
    WeeklyScheduleInfo schedule, {
    DateTime? occurrenceDate,
  }) {
    final date = occurrenceDate ?? _statusDateForSchedule(schedule);
    final approved = _scheduleExceptionForDate(schedule, date, 'approved');
    if (approved != null &&
        _scheduleExceptionStillApplies(schedule, approved)) {
      return 'cancelled';
    }
    if (_scheduleExceptionForDate(schedule, date, 'pending') != null) {
      return 'cancellation_pending';
    }
    return schedule.status;
  }

  @override
  void initState() {
    super.initState();
    _repo = UniSpaceRepository(Supabase.instance.client);
    _role = widget.user.role;
    _page = _role.defaultPage;
    _loadAll();
    _subscribeRealtime();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    if (_channel != null) Supabase.instance.client.removeChannel(_channel!);
    super.dispose();
  }

  void _subscribeRealtime() {
    final client = Supabase.instance.client;
    _channel = client.channel('unispace-live-${widget.user.id}')
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'rooms',
        callback: (_) => _loadAll(silent: true),
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'bookings',
        callback: (_) => _loadAll(silent: true),
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'notifications',
        callback: (_) => _loadAll(silent: true),
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'study_groups',
        callback: (_) => _loadAll(silent: true),
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'group_members',
        callback: (_) => _loadAll(silent: true),
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'group_join_requests',
        callback: (_) => _loadAll(silent: true),
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'room_requests',
        callback: (_) => _loadAll(silent: true),
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'booking_slips',
        callback: (_) => _loadAll(silent: true),
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'profiles',
        callback: (_) => _loadAll(silent: true),
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'events',
        callback: (_) => _loadAll(silent: true),
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'weekly_teacher_schedules',
        callback: (_) => _loadAll(silent: true),
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'weekly_schedule_exceptions',
        callback: (_) => _loadAll(silent: true),
      )
      ..subscribe();
  }

  Future<void> _loadAll({bool silent = false}) async {
    if (!silent && mounted)
      setState(() {
        _loading = true;
        _error = null;
      });
    try {
      final users = await _repo.fetchUsers();
      final userMap = {for (final u in users) u.id: u};
      final rooms = await _repo.fetchRooms();
      final bookings = await _repo.fetchBookings(_role, userMap);
      final groups = _role == UniRole.student
          ? await _repo.fetchGroups(userMap)
          : <StudyGroupInfo>[];
      final notifications = await _repo.fetchNotifications();
      final requests = _role == UniRole.teacher || _role == UniRole.admin
          ? await _repo.fetchRequests(_role, userMap)
          : <RoomRequestInfo>[];
      final events = await _repo.fetchEvents();
      final weeklySchedules = _role == UniRole.teacher || _role == UniRole.admin
          ? await _repo.fetchWeeklySchedules()
          : <WeeklyScheduleInfo>[];
      final scheduleExceptions =
          _role == UniRole.teacher || _role == UniRole.admin
          ? await _repo.fetchScheduleExceptions(null)
          : <ScheduleExceptionInfo>[];
      final List<SlotAvailability> todaySlots;
      final Map<String, List<SlotAvailability>> todaySlotsByRoom;
      if (rooms.isNotEmpty) {
        final todaySlotEntries = await Future.wait(
          rooms.map(
            (r) async => MapEntry(
              r.id,
              await _repo.fetchSlotAvailability(
                roomId: r.id,
                date: DateTime.now(),
              ),
            ),
          ),
        );
        todaySlotsByRoom = {
          for (final entry in todaySlotEntries) entry.key: entry.value,
        };
        todaySlots = todaySlotEntries.expand((entry) => entry.value).toList();
      } else {
        todaySlots = [];
        todaySlotsByRoom = {};
      }

      if (!mounted) return;
      setState(() {
        _users = users;
        _rooms = rooms;
        _bookings = bookings;
        _groups = groups;
        _notifications = notifications;
        _requests = requests;
        _events = events;
        _todaySlots = todaySlots;
        _todaySlotsByRoom = todaySlotsByRoom;
        _weeklySchedules = weeklySchedules;
        _scheduleExceptions = scheduleExceptions;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _navigate(String page) => setState(() => _page = page);

  void _showToast(String message) {
    _toastTimer?.cancel();
    setState(() {
      _toastMessage = message;
      _toastVisible = true;
    });
    _toastTimer = Timer(const Duration(milliseconds: 3500), () {
      if (mounted) setState(() => _toastVisible = false);
    });
  }

  Future<void> _runAction(
    Future<void> Function() action,
    String success,
  ) async {
    try {
      await action();
      await _loadAll(silent: true);
      _showToast(success);
    } catch (e) {
      _showToast('⚠️ ${_friendlyError(e)}');
    }
  }
}
