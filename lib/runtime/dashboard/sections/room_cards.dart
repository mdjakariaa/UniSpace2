part of 'package:unispace/app/unispace_runtime.dart';

mixin _RoomCardsSection on _DashboardStateBase {
  Widget _roomGrid(List<RoomInfo> rooms, {bool adminMode = false}) {
    if (!adminMode) {
      return _responsiveGrid(
        minTileWidth: 280,
        aspectRatio: 0.92,
        children: rooms
            .map((room) => _roomCard(room, adminMode: false))
            .toList(),
        bottom: 28,
      );
    }
    // Admin mode: use a LayoutBuilder-driven 2-col grid on mobile, list on desktop
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        if (!isMobile) {
          // Desktop: clean vertical list of horizontal cards
          return Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: Column(
              children: rooms.asMap().entries.map((e) {
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: e.key < rooms.length - 1 ? 12 : 0,
                  ),
                  child: _adminRoomListCard(e.value),
                );
              }).toList(),
            ),
          );
        }
        // Mobile: 2-column grid of compact cards
        final colWidth = (constraints.maxWidth - 12) / 2;
        return Padding(
          padding: const EdgeInsets.only(bottom: 28),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: rooms
                .map(
                  (room) => SizedBox(
                    width: colWidth,
                    child: _adminRoomCompactCard(room),
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }

  // Desktop admin card — horizontal list item style
  Widget _adminRoomListCard(RoomInfo room) {
    const statusColor = AppPalette.accent3;
    return Container(
      decoration: BoxDecoration(
        color: AppPalette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPalette.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            // Room icon
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: room.colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(room.icon, style: const TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(width: 16),
            // Room info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room.name,
                    style: _body(size: 15, weight: FontWeight.w800),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: AppPalette.text2,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          room.location,
                          style: _body(size: 12, color: AppPalette.text2),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(
                        Icons.event_seat_rounded,
                        size: 13,
                        color: AppPalette.text2,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Capacity: ${room.capacity}',
                        style: _body(size: 12, color: AppPalette.text2),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Status chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: statusColor.withOpacity(0.30)),
              ),
              child: Text(
                '● Slot Based',
                style: _body(
                  size: 11,
                  color: statusColor,
                  weight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Action buttons
            InkWell(
              onTap: () => _showRoomDialog(room: room),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: AppPalette.accent.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppPalette.accent.withOpacity(0.30),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.edit_rounded,
                      size: 14,
                      color: AppPalette.accent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Edit',
                      style: _body(
                        size: 12,
                        color: AppPalette.accent,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => _confirmAndDeleteRoom(room),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: AppPalette.danger.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppPalette.danger.withOpacity(0.30),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 14,
                      color: AppPalette.danger,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Delete',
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
          ],
        ),
      ),
    );
  }

  // Mobile admin card — compact 2-column card
  Widget _adminRoomCompactCard(RoomInfo room) {
    const statusColor = AppPalette.accent3;
    return Container(
      decoration: BoxDecoration(
        color: AppPalette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPalette.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Coloured header strip
          Container(
            height: 72,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: room.colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Text(room.icon, style: const TextStyle(fontSize: 28)),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.30),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '● Slot',
                      style: _body(
                        size: 9,
                        color: statusColor,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Info section
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  room.name,
                  style: _body(size: 13, weight: FontWeight.w800),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 3),
                Text(
                  room.location,
                  style: _body(size: 11, color: AppPalette.text2),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.event_seat_rounded,
                      size: 11,
                      color: AppPalette.text2,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${room.capacity} seats',
                      style: _body(size: 11, color: AppPalette.text2),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Buttons stacked vertically for narrow columns
                SizedBox(
                  width: double.infinity,
                  child: InkWell(
                    onTap: () => _showRoomDialog(room: room),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: AppPalette.accent.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppPalette.accent.withOpacity(0.30),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.edit_rounded,
                            size: 13,
                            color: AppPalette.accent,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Edit',
                            style: _body(
                              size: 12,
                              color: AppPalette.accent,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: InkWell(
                    onTap: () => _confirmAndDeleteRoom(room),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: AppPalette.danger.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppPalette.danger.withOpacity(0.30),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            size: 13,
                            color: AppPalette.danger,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Delete',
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
            ),
          ),
        ],
      ),
    );
  }

  // Extracted confirmation dialog for room deletion (used by both card types)
  Future<void> _confirmAndDeleteRoom(RoomInfo room) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppPalette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppPalette.border),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppPalette.danger.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                color: AppPalette.danger,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Delete Room',
                style: _body(size: 16, weight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Delete "${room.name}"?',
              style: _body(size: 14, weight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppPalette.danger.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppPalette.danger.withOpacity(0.20)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppPalette.danger,
                    size: 15,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This will permanently delete the room and all its bookings. This cannot be undone.',
                      style: _body(
                        size: 11,
                        color: AppPalette.danger,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          _outlineButton('Cancel', () => Navigator.pop(ctx, false)),
          InkWell(
            onTap: () => Navigator.pop(ctx, true),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              decoration: BoxDecoration(
                color: AppPalette.danger,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Delete',
                style: _body(
                  size: 13,
                  color: Colors.white,
                  weight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (ok == true)
      _runAction(() => _repo.deleteRoom(room.id), '🗑️ Room deleted!');
  }

  Widget _roomSlotUsageBar(RoomInfo room) {
    final slots = (_todaySlotsByRoom[room.id] ?? const <SlotAvailability>[])
        .where((slot) => slot.totalSeats > 0)
        .toList();
    final totalSlots = slots.length;
    final bookedSlots = slots
        .where(
          (slot) =>
              slot.bookedSeats > 0 ||
              slot.isBlockedByAdmin ||
              slot.isFullyBooked,
        )
        .length;
    final displayBooked = math.min(bookedSlots, totalSlots);
    final fill = totalSlots == 0
        ? 0.0
        : (bookedSlots / totalSlots).clamp(0.0, 1.0).toDouble();
    final fillPercent = (fill * 100).round();
    final fillColor = fillPercent <= 50
        ? AppPalette.accent3
        : fillPercent <= 80
        ? AppPalette.warn
        : AppPalette.danger;
    final label = totalSlots == 0
        ? 'No slots available'
        : '$displayBooked / $totalSlots slots booked';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: fill),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 5,
                backgroundColor: AppPalette.surface2,
                valueColor: AlwaysStoppedAnimation<Color>(fillColor),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: _body(
            size: 11,
            color: totalSlots == 0 ? AppPalette.text3 : fillColor,
            weight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _roomCard(RoomInfo room, {bool adminMode = false}) {
    const statusColor = AppPalette.accent3;
    return _SurfaceCard(
      padding: EdgeInsets.zero,
      clip: true,
      onTap: adminMode ? null : () => _openBooking(room),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: room.colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Text(room.icon, style: const TextStyle(fontSize: 42)),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.20),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '● Slot Based',
                      style: _body(
                        size: 11,
                        color: statusColor,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _heading(room.name, size: 15),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Text(
                      '📍 ${room.location}',
                      style: _body(size: 12, color: AppPalette.text2),
                    ),
                    Text(
                      'Capacity: ${room.capacity}',
                      style: _body(size: 12, color: AppPalette.text2),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppPalette.surface2,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppPalette.border),
                  ),
                  child: Text(
                    adminMode
                        ? 'Teacher assignment uses room + date + slot conflict checking.'
                        : 'Open this room to view per-slot total seats, available seats and blocked teacher slots.',
                    style: _body(
                      size: 11,
                      color: AppPalette.text2,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (!adminMode) _roomSlotUsageBar(room),
                if (!adminMode) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: room.tags.map((tag) => _tag(tag)).toList(),
                  ),
                  const SizedBox(height: 14),
                  _gradientButton(
                    'View Slot Availability',
                    () => _openBooking(room),
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _outlineButton(
                          '✏️ Edit / Assign',
                          () => _showRoomDialog(room: room),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _actionButton(
                        '🗑️ Delete',
                        AppPalette.danger,
                        () => _confirmAndDeleteRoom(room),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _slotAvailabilityCard(
    SlotAvailability slot, {
    required bool selected,
    required bool forAdmin,
    VoidCallback? onTap,
  }) {
    final selectable = onTap != null;
    final color = slot.statusColor;
    final bg = selected
        ? AppPalette.accent.withOpacity(0.18)
        : color.withOpacity(selectable ? 0.08 : 0.12);
    final border = selected ? AppPalette.accent : color.withOpacity(0.35);
    final subtitle = slot.isBlockedByAdmin
        ? 'Teacher Assigned${slot.teacherName == null || slot.teacherName!.isEmpty ? '' : ': ${slot.teacherName}'}'
        : 'Total Seats: ${slot.totalSeats} • Available Seats: ${slot.availableSeats}';
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: selectable ? 1 : 0.62,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      slot.timeSlot,
                      style: _body(
                        size: 12,
                        color: selected ? AppPalette.accent : AppPalette.text,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (selected)
                    const Text('✓', style: TextStyle(color: AppPalette.accent)),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: _body(size: 11, color: AppPalette.text2, height: 1.35),
              ),
              const SizedBox(height: 8),
              _statusPill(slot.statusLabel, color),
              if (forAdmin && !selectable) ...[
                const SizedBox(height: 6),
                Text(
                  slot.isBlockedByAdmin
                      ? 'Not selectable: already blocked by Admin.'
                      : 'Not selectable: student bookings exist or no seats left.',
                  style: _body(size: 10.5, color: AppPalette.warn, height: 1.3),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
