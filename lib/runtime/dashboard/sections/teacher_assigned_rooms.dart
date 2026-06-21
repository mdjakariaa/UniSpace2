part of 'package:unispace/app/unispace_runtime.dart';

mixin _TeacherAssignedRoomsSection on _DashboardStateBase {
  Widget _teacherAssignedRoomsPage() {
    final filtered = _filteredTeacherAssignedRoomItems();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'Assigned Rooms 🏫',
          'View and filter your admin-assigned room schedules, buildings, and release requests.',
        ),

        // Filters Container
        _SurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Building Filter
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Building:',
                    style: _body(
                      size: 13,
                      weight: FontWeight.bold,
                      color: AppPalette.text2,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['All', 'RKB', 'RAB', 'Other'].map((bldg) {
                          final isSelected = _teacherBuildingFilter == bldg;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(
                                bldg,
                                style: _body(
                                  size: 12,
                                  color: isSelected
                                      ? Colors.white
                                      : AppPalette.text2,
                                  weight: FontWeight.bold,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: AppPalette.accent,
                              backgroundColor: AppPalette.surface2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              onSelected: (val) {
                                if (val)
                                  setState(() => _teacherBuildingFilter = bldg);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Status Filter
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Status:',
                    style: _body(
                      size: 13,
                      weight: FontWeight.bold,
                      color: AppPalette.text2,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: const [
                          'All',
                          'Active',
                          'Cancelled',
                          'My Bookings',
                        ].map((status) {
                          final statusLabel =
                              status == 'Active' ? 'Booked' : status;
                          final isSelected = _teacherStatusFilter == status;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(
                                statusLabel,
                                style: _body(
                                  size: 12,
                                  color: isSelected
                                      ? Colors.white
                                      : AppPalette.text2,
                                  weight: FontWeight.bold,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: AppPalette.accent2,
                              backgroundColor: AppPalette.surface2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              onSelected: (val) {
                                if (val)
                                  setState(() => _teacherStatusFilter = status);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Date Picker Filter
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: AppPalette.text2,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Filter by Date:',
                    style: _body(
                      size: 13,
                      weight: FontWeight.bold,
                      color: AppPalette.text2,
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _teacherDateFilter ?? DateTime.now(),
                        firstDate: DateTime.now().subtract(
                          const Duration(days: 365),
                        ),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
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
                        setState(() => _teacherDateFilter = picked);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.surface2,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppPalette.border),
                      ),
                      child: Text(
                        _teacherDateFilter == null
                            ? 'Select Date'
                            : _dateDisplay(_isoDate(_teacherDateFilter!)),
                        style: _body(
                          size: 13,
                          color: _teacherDateFilter == null
                              ? AppPalette.text3
                              : AppPalette.text,
                        ),
                      ),
                    ),
                  ),
                  if (_teacherDateFilter != null) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(
                        Icons.clear_rounded,
                        size: 18,
                        color: AppPalette.danger,
                      ),
                      onPressed: () =>
                          setState(() => _teacherDateFilter = null),
                      tooltip: 'Clear Date Filter',
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Schedules List
        filtered.isEmpty
            ? _emptyState(
                'No assigned rooms match filters',
                'Change your building, status, or date filters to find assigned rooms.',
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  final schedule = item.schedule;
                  if (schedule != null) {
                    return _teacherAssignedScheduleCard(schedule);
                  }
                  return _teacherAssignedBookingCard(item.booking!);
                },
              ),
      ],
    );
  }

  Widget _teacherAssignedScheduleCard(WeeklyScheduleInfo schedule) {
    final occurrenceDate = _statusDateForSchedule(schedule);
    final displayStatus = _displayStatusForSchedule(
      schedule,
      occurrenceDate: occurrenceDate,
    );
    final hasPendingSkip = displayStatus == 'cancellation_pending';
    final isCancelled = displayStatus == 'cancelled';
    final cancellable = displayStatus == 'active';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _SurfaceCard(
        padding: const EdgeInsets.all(18),
        borderColor: hasPendingSkip
            ? AppPalette.warn.withOpacity(0.35)
            : AppPalette.border,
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
                      _heading(schedule.roomName, size: 16),
                      const SizedBox(height: 4),
                      Text(
                        '📍 ${schedule.roomLocation}',
                        style: _body(size: 12, color: AppPalette.text2),
                      ),
                    ],
                  ),
                ),
                _statusFromText(displayStatus, activeLabel: 'Booked'),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                Text(
                  '📅 Every ${schedule.dayName} (Next: ${_dateDisplay(_isoDate(occurrenceDate))})',
                  style: _body(size: 12, color: AppPalette.text2),
                ),
                Text(
                  '🕓 ${schedule.timeSlot}',
                  style: _body(size: 12, color: AppPalette.text2),
                ),
                Text(
                  '🧰 Weekly Schedule',
                  style: _body(size: 12, color: AppPalette.text2),
                ),
              ],
            ),
            if (!isCancelled) ...[
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: cancellable
                    ? _actionButton(
                        'Cancel Slot',
                        AppPalette.warn,
                        () => _showTeacherSkipDialog(schedule),
                      )
                    : _plain(
                        hasPendingSkip
                            ? 'Skipped for this date'
                            : 'No action available',
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _teacherAssignedBookingCard(BookingInfo booking) {
    final status = _bookingCurrentStatus(booking);
    final isCancelled = _bookingIsCancelled(booking);
    final cancellable = !isCancelled && !_bookingIsCompleted(booking);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _SurfaceCard(
        padding: const EdgeInsets.all(18),
        borderColor: AppPalette.accent3.withOpacity(0.28),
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
                    color: AppPalette.accent3.withOpacity(0.13),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppPalette.accent3.withOpacity(0.28),
                    ),
                  ),
                  child: const Text('📌', style: TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _heading(booking.roomName, size: 16),
                      const SizedBox(height: 4),
                      Text(
                        '📍 ${booking.roomLocation}',
                        style: _body(size: 12, color: AppPalette.text2),
                      ),
                    ],
                  ),
                ),
                _statusFromText(status, activeLabel: 'Booked'),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                Text(
                  '📅 ${booking.displayDate}',
                  style: _body(size: 12, color: AppPalette.text2),
                ),
                Text(
                  '🕓 ${booking.timeRange}',
                  style: _body(size: 12, color: AppPalette.text2),
                ),
                Text(
                  '🧰 Teacher Booking',
                  style: _body(size: 12, color: AppPalette.text2),
                ),
                if (booking.purpose.trim().isNotEmpty)
                  Text(
                    '📝 ${booking.purpose}',
                    style: _body(size: 12, color: AppPalette.text2),
                  ),
              ],
            ),
            if (!isCancelled) ...[
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: cancellable
                    ? _actionButton(
                        'Cancel Slot',
                        AppPalette.warn,
                        () => _runAction(
                          () => _repo.cancelBooking(booking.id),
                          '✅ Slot cancelled.',
                        ),
                      )
                    : _plain('No action available'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
