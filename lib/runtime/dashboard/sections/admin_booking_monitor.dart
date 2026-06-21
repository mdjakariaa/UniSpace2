part of 'package:unispace/app/unispace_runtime.dart';

mixin _AdminBookingMonitorSection on _DashboardStateBase {
  Widget _adminMonitor() {
    final schedules = _filteredAdminTeacherSchedules();

    // Compute counts for summary bar
    int activeCount = 0, cancelledCount = 0;
    for (final s in schedules) {
      if (s.status == 'active')
        activeCount++;
      else if (s.status == 'cancelled')
        cancelledCount++;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Modern Header ─────────────────────────────────────────────
        Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppPalette.accent.withOpacity(0.15),
                AppPalette.accent2.withOpacity(0.10),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppPalette.accent.withOpacity(0.20)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppPalette.accent, AppPalette.accent2],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.monitor_heart_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Booking Monitor',
                      style: _body(size: 20, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Monitor teacher room bookings, conflicts, date filters, and slot availability',
                      style: _body(
                        size: 12,
                        color: AppPalette.text2,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppPalette.accent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppPalette.accent.withOpacity(0.30),
                  ),
                ),
                child: Text(
                  '${schedules.length} schedule${schedules.length == 1 ? '' : 's'}',
                  style: _body(
                    size: 12,
                    color: AppPalette.accent,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Summary Chips ─────────────────────────────────────────────
        if (schedules.isNotEmpty) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _monitorChip('Booked', activeCount, AppPalette.accent),
                const SizedBox(width: 8),
                _monitorChip('Cancelled', cancelledCount, AppPalette.danger),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // ── Filters ───────────────────────────────────────────────────
        _adminBookingFilters(),
        const SizedBox(height: 16),

        // ── Weekly Schedule Cards ─────────────────────────────────────
        schedules.isEmpty
            ? _emptyState(
                'No teacher weekly schedules found',
                'Assign a teacher from Room Management or clear filters.',
              )
            : _adminBookingCards(schedules),
      ],
    );
  }

  Widget _monitorChip(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(
            '$count $label',
            style: _body(size: 12, color: color, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _adminBookingCards(List<WeeklyScheduleInfo> schedules) {
    return Column(
      children: schedules.asMap().entries.map((e) {
        final s = e.value;
        final statusText = s.status;
        final isActive = statusText == 'active';

        final statusColor = !isActive
            ? AppPalette.danger
            : AppPalette.accent; // active

        final statusIcon = !isActive ? '✕' : '●';
        final canCancel = isActive;

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            decoration: BoxDecoration(
              color: AppPalette.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isActive
                    ? AppPalette.accent.withOpacity(0.30)
                    : AppPalette.danger.withOpacity(0.15),
                width: isActive ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: isActive
                      ? AppPalette.accent.withOpacity(0.06)
                      : Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Avatar
                      _avatar(_initials(s.teacherName), size: 40, radius: 11),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.teacherName,
                              style: _body(size: 14, weight: FontWeight.w700),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s.roomName,
                              style: _body(size: 12, color: AppPalette.accent),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      // Status badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: statusColor.withOpacity(0.30),
                          ),
                        ),
                        child: Text(
                          '$statusIcon ${isActive ? "Booked" : "Cancelled"}',
                          style: _body(
                            size: 11,
                            color: statusColor,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Details row
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppPalette.surface2,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        _bookingDetailItem(
                          Icons.meeting_room_outlined,
                          s.roomLocation,
                        ),
                        _bookingDetailDivider(),
                        _bookingDetailItem(
                          Icons.calendar_today_outlined,
                          '${s.fullDayLabel} (Next: ${s.nextDateDisplay})',
                        ),
                        _bookingDetailDivider(),
                        _bookingDetailItem(Icons.schedule_outlined, s.timeSlot),
                      ],
                    ),
                  ),
                  // Cancel action
                  if (canCancel) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: InkWell(
                        onTap: () => _runAction(
                          () => _repo.cancelWeeklySchedule(s.id),
                          '✅ Weekly Schedule cancelled by Admin',
                        ),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppPalette.danger.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppPalette.danger.withOpacity(0.30),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cancel_outlined,
                                color: AppPalette.danger,
                                size: 15,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Cancel Schedule',
                                style: _body(
                                  size: 12,
                                  color: AppPalette.danger,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _bookingDetailItem(IconData icon, String text) => Expanded(
    child: Row(
      children: [
        Icon(icon, size: 13, color: AppPalette.text2),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            style: _body(size: 11, color: AppPalette.text2),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );

  Widget _bookingDetailDivider() => Container(
    width: 1,
    height: 16,
    margin: const EdgeInsets.symmetric(horizontal: 8),
    color: AppPalette.border,
  );

  Widget _bookingTable(
    List<BookingInfo> bookings, {
    bool studentActions = false,
    bool teacherActions = false,
    bool adminActions = false,
  }) {
    return _tableCard(
      headers: adminActions
          ? const ['Teacher/User', 'Room', 'Date & Slot', 'Status', 'Action']
          : const ['Room', 'Date & Time', 'Purpose', 'Status', 'Action'],
      flexes: const [2, 2, 2, 1, 1],
      rows: bookings.map((b) {
        final studentCancellable = studentActions && _bookingIsUpcoming(b);
        final teacherCancellable =
            b.canRequestTeacherCancellation && !_bookingIsCompleted(b);
        final statusText = (studentActions || teacherActions)
            ? _bookingCurrentStatus(b)
            : b.status;

        if (adminActions) {
          return [
            _userMini(_initials(b.userName), b.userName),
            _twoLine(b.roomName, b.roomLocation),
            _twoLine(b.displayDate, b.timeRange),
            _statusFromText(b.status),
            b.status == 'active' || b.status == 'confirmed'
                ? _smallIcon(
                    '✕',
                    onTap: () => _runAction(
                      () => _repo.cancelBooking(b.id),
                      '✅ Booking cancelled by Admin',
                    ),
                  )
                : _plain('—'),
          ];
        }
        return [
          _twoLine(b.roomName, b.roomLocation),
          _twoLine(b.displayDate, b.timeRange),
          _plain(b.isTeacherRoomBooking ? b.facilitiesText : b.purpose),
          _statusFromText(statusText),
          if (studentActions)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _smallIcon(
                  '🧾',
                  onTap: () async {
                    try {
                      final slip = await _repo.fetchBookingSlip(b.id);
                      if (mounted) _showBookingSlip(slip);
                    } catch (e) {
                      _showToast('⚠️ ${_friendlyError(e)}');
                    }
                  },
                ),
                if (studentCancellable)
                  _smallIcon(
                    '✕',
                    onTap: () => _runAction(
                      () => _repo.cancelBooking(b.id),
                      '✅ Booking cancelled and slot availability recalculated',
                    ),
                  ),
              ],
            )
          else if (teacherActions)
            _plain('—')
          else
            _plain('—'),
        ];
      }).toList(),
    );
  }

  List<WeeklyScheduleInfo> _filteredAdminTeacherSchedules() {
    return _weeklySchedules.where((s) {
      if (_adminTeacherFilter != 'all' && s.teacherId != _adminTeacherFilter) {
        return false;
      }
      if (_adminRoomFilter != 'all' && s.roomId != _adminRoomFilter) {
        return false;
      }
      if (_adminBuildingFilter != 'all') {
        final room = _roomById(s.roomId);
        if (room == null ||
            !_matchesBuildingFilter(room.building, _adminBuildingFilter)) {
          return false;
        }
      }
      if (_adminDayFilter != 'all') {
        final dow = int.tryParse(_adminDayFilter);
        if (dow != null && s.dayOfWeek != dow) return false;
      }
      if (_adminSlotFilter != 'all') {
        final label = fixedTeacherSlots[_adminSlotFilter] ?? '';
        if (s.timeSlot != label) return false;
      }
      return true;
    }).toList();
  }

  Widget _adminBookingFilters() {
    final hasFilters =
        _adminTeacherFilter != 'all' ||
        _adminRoomFilter != 'all' ||
        _adminBuildingFilter != 'all' ||
        _adminSlotFilter != 'all' ||
        _adminDayFilter != 'all';

    return Container(
      decoration: BoxDecoration(
        color: AppPalette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPalette.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppPalette.surface2,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              border: Border(bottom: BorderSide(color: AppPalette.border)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.filter_list_rounded,
                  size: 16,
                  color: AppPalette.accent,
                ),
                const SizedBox(width: 8),
                Text(
                  'Filters',
                  style: _body(
                    size: 13,
                    weight: FontWeight.w700,
                    color: AppPalette.text,
                  ),
                ),
                const Spacer(),
                if (hasFilters)
                  InkWell(
                    onTap: () => setState(() {
                      _adminTeacherFilter = 'all';
                      _adminRoomFilter = 'all';
                      _adminBuildingFilter = 'all';
                      _adminSlotFilter = 'all';
                      _adminDayFilter = 'all';
                    }),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.warn.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppPalette.warn.withOpacity(0.30),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.close_rounded,
                            size: 13,
                            color: AppPalette.warn,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Clear',
                            style: _body(
                              size: 11,
                              color: AppPalette.warn,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Filter controls
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                // Teacher filter
                _filterField(
                  label: '👨‍🏫 Teacher',
                  child: DropdownButtonFormField<String>(
                    value: _adminTeacherFilter,
                    dropdownColor: AppPalette.surface2,
                    decoration: _inputDecoration('All Teachers'),
                    isExpanded: true,
                    items: [
                      const DropdownMenuItem(
                        value: 'all',
                        child: Text('All Teachers'),
                      ),
                      ..._teachers.map(
                        (t) => DropdownMenuItem(
                          value: t.id,
                          child: Text(
                            '${t.fullName} • ${t.email}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => _adminTeacherFilter = v ?? 'all'),
                  ),
                  width: 240,
                ),
                // Room filter
                _filterField(
                  label: '🏫 Room',
                  child: DropdownButtonFormField<String>(
                    value: _adminRoomFilter,
                    dropdownColor: AppPalette.surface2,
                    decoration: _inputDecoration('All Rooms'),
                    isExpanded: true,
                    items: [
                      const DropdownMenuItem(
                        value: 'all',
                        child: Text('All Rooms'),
                      ),
                      ..._rooms.map(
                        (r) => DropdownMenuItem(
                          value: r.id,
                          child: Text(r.name, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => _adminRoomFilter = v ?? 'all'),
                  ),
                  width: 200,
                ),
                // Building filter
                _filterField(
                  label: 'Building',
                  child: DropdownButtonFormField<String>(
                    value: _adminBuildingFilter,
                    dropdownColor: AppPalette.surface2,
                    decoration: _inputDecoration('All Buildings'),
                    isExpanded: true,
                    items: [
                      const DropdownMenuItem(
                        value: 'all',
                        child: Text('All Buildings'),
                      ),
                      ..._buildingFilterOptions.map(
                        (building) => DropdownMenuItem(
                          value: building,
                          child: Text(
                            building,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => _adminBuildingFilter = v ?? 'all'),
                  ),
                  width: 190,
                ),
                // Day of Week filter
                _filterField(
                  label: '📅 Day of Week',
                  child: DropdownButtonFormField<String>(
                    value: _adminDayFilter,
                    dropdownColor: AppPalette.surface2,
                    decoration: _inputDecoration('All Days'),
                    isExpanded: true,
                    items: [
                      const DropdownMenuItem(
                        value: 'all',
                        child: Text('All Days'),
                      ),
                      const DropdownMenuItem(value: '0', child: Text('Sunday')),
                      const DropdownMenuItem(value: '1', child: Text('Monday')),
                      const DropdownMenuItem(
                        value: '2',
                        child: Text('Tuesday'),
                      ),
                      const DropdownMenuItem(
                        value: '3',
                        child: Text('Wednesday'),
                      ),
                      const DropdownMenuItem(
                        value: '4',
                        child: Text('Thursday'),
                      ),
                      const DropdownMenuItem(value: '5', child: Text('Friday')),
                      const DropdownMenuItem(
                        value: '6',
                        child: Text('Saturday'),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => _adminDayFilter = v ?? 'all'),
                  ),
                  width: 180,
                ),
                // Slot filter
                _filterField(
                  label: '🕐 Time Slot',
                  child: DropdownButtonFormField<String>(
                    value: _adminSlotFilter,
                    dropdownColor: AppPalette.surface2,
                    decoration: _inputDecoration('All Slots'),
                    isExpanded: true,
                    items: [
                      const DropdownMenuItem(
                        value: 'all',
                        child: Text('All Slots'),
                      ),
                      ...fixedTeacherSlots.entries.map(
                        (e) => DropdownMenuItem(
                          value: e.key,
                          child: Text(e.value, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => _adminSlotFilter = v ?? 'all'),
                  ),
                  width: 220,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterField({
    required String label,
    required Widget child,
    required double width,
  }) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 5),
            child: Text(
              label,
              style: _body(
                size: 11,
                color: AppPalette.text2,
                weight: FontWeight.w600,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }

  Widget _userTable() {
    return _tableCard(
      headers: const ['User', 'Role', 'Bookings', 'Status', 'Actions'],
      flexes: const [3, 1, 1, 1, 2],
      rows: _users.map((u) {
        final count = _bookings.where((b) => b.userId == u.id).length;
        final isActive = u.status == 'active';
        return [
          _userCell(u.initials, u.fullName, u.email),
          _roleTag(u.role.label, _roleColor(u.role)),
          _plain('$count'),
          _statusPill(
            isActive ? '● Active' : '◌ Inactive',
            isActive ? AppPalette.accent3 : AppPalette.warn,
          ),
          _actionButton('Edit', AppPalette.accent, () => _showUserDialog(u)),
        ];
      }).toList(),
    );
  }
}
