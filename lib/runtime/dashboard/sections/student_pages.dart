part of 'package:unispace/app/unispace_runtime.dart';

mixin _StudentPagesSection on _DashboardStateBase {
  Widget _roomsPage() {
    final filtered = _filterRooms(_rooms);
    final isTeacher = _role == UniRole.teacher;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'Browse Rooms',
          isTeacher
              ? 'Book full room slots for one selected date. Teacher bookings block all seats for students.'
              : 'Find and book study rooms in real-time across campus',
        ),
        _chips(
          [
            'All Rooms',
            'Available',
            'Computers',
            'Projector',
            '≥ 20 Seats',
            'RKB',
            'RAB',
          ],
          _activeRoomFilter,
          (value) => setState(() => _activeRoomFilter = value),
        ),
        filtered.isEmpty
            ? _emptyState(
                'No matching rooms',
                'Try another filter or ask Admin to add rooms.',
              )
            : _roomGrid(filtered),
      ],
    );
  }

  List<RoomInfo> _filterRooms(List<RoomInfo> rooms) {
    switch (_activeRoomFilter) {
      case 'Available':
        return rooms.where((r) => !r.isFull && !r.isPending).toList();
      case 'Computers':
        return rooms
            .where(
              (r) => r.tags.any((t) => t.toLowerCase().contains('computer')),
            )
            .toList();
      case 'Projector':
        return rooms
            .where(
              (r) => r.tags.any((t) => t.toLowerCase().contains('projector')),
            )
            .toList();
      case '≥ 20 Seats':
        return rooms.where((r) => r.capacity >= 20).toList();
      case 'RKB':
        return rooms
            .where((r) => r.building.toLowerCase().contains('rkb'))
            .toList();
      case 'RAB':
        return rooms
            .where((r) => r.building.toLowerCase().contains('rab'))
            .toList();
      default:
        return rooms;
    }
  }

  Widget _myBookingsPage() {
    final bookings = _filteredBookings(_bookings);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'My Bookings',
          'Track your upcoming and past room reservations',
        ),
        _chips(
          ['All', 'Upcoming', 'Completed', 'Cancelled'],
          _activeBookingFilter,
          (value) => setState(() => _activeBookingFilter = value),
        ),
        bookings.isEmpty
            ? _emptyState('No bookings yet', 'Book a seat from Browse Rooms.')
            : _bookingTable(bookings, studentActions: true),
      ],
    );
  }

  List<BookingInfo> _filteredBookings(List<BookingInfo> bookings) {
    switch (_activeBookingFilter) {
      case 'Upcoming':
        return bookings.where(_bookingIsUpcoming).toList();
      case 'Completed':
        return bookings.where(_bookingIsCompleted).toList();
      case 'Cancelled':
        return bookings.where(_bookingIsCancelled).toList();
      default:
        return bookings;
    }
  }

  bool _bookingIsCancelled(BookingInfo booking) {
    final normalized = booking.status.toLowerCase().trim();
    return normalized == 'cancelled' || normalized == 'canceled';
  }

  bool _bookingIsCompleted(BookingInfo booking) {
    if (_bookingIsCancelled(booking)) return false;
    final normalized = booking.status.toLowerCase().trim();
    if (normalized == 'completed') return true;
    final end = _bookingDateTime(booking, booking.endTime);
    if (end == null) return false;
    return !DateTime.now().isBefore(end);
  }

  bool _bookingIsUpcoming(BookingInfo booking) {
    if (_bookingIsCancelled(booking)) return false;
    if (booking.status.toLowerCase().trim() == 'completed') return false;
    final end = _bookingDateTime(booking, booking.endTime);
    if (end == null) return false;
    return DateTime.now().isBefore(end);
  }

  String _bookingCurrentStatus(BookingInfo booking) {
    if (_bookingIsCancelled(booking)) return 'cancelled';
    if (_bookingIsCompleted(booking)) return 'completed';
    final normalized = booking.status.toLowerCase().trim();
    if (normalized == 'pending') return 'pending';
    if (normalized == 'cancellation_pending') return 'cancellation_pending';
    if (normalized == 'active') return 'active';
    if (normalized == 'released') return 'released';
    if (normalized == 'approved') return 'approved';
    if (normalized == 'rejected') return 'rejected';
    return 'confirmed';
  }

  DateTime? _bookingDateTime(BookingInfo booking, String timeText) {
    final date = DateTime.tryParse(booking.date);
    if (date == null || timeText.trim().isEmpty) return null;

    var raw = timeText.trim().toUpperCase();
    final hasAm = raw.endsWith('AM');
    final hasPm = raw.endsWith('PM');
    if (hasAm || hasPm) raw = raw.substring(0, raw.length - 2).trim();
    raw = raw
        .replaceAll(RegExp(r'[^0-9:\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ');

    final parts = raw.split(':');
    var hour = int.tryParse(parts.isNotEmpty ? parts[0].trim() : '') ?? 0;
    final minute = int.tryParse(parts.length > 1 ? parts[1].trim() : '') ?? 0;

    if (hasPm && hour < 12) hour += 12;
    if (hasAm && hour == 12) hour = 0;

    hour = hour.clamp(0, 23);
    final clampMinute = minute.clamp(0, 59);

    return DateTime(date.year, date.month, date.day, hour, clampMinute);
  }

  bool _slotHasEnded(DateTime date, SlotAvailability slot) {
    final parts = slot.slotKey.split('|');
    if (parts.length != 2) return false;
    final endParts = parts[1].split(':');
    if (endParts.length < 2) return false;
    final hour = int.tryParse(endParts[0]);
    final minute = int.tryParse(endParts[1]);
    if (hour == null || minute == null) return false;
    final end = DateTime(date.year, date.month, date.day, hour, minute);
    return !DateTime.now().isBefore(end);
  }

  Widget _groupsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'Group Study',
          'Create date and time-slot based study groups, request to join, and manage members.',
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            SizedBox(
              width: 190,
              child: _gradientButton('＋ Create Group', _showCreateGroupDialog),
            ),
            SizedBox(
              width: 240,
              child: _outlineButton(
                'ℹ️ Joining needs admin approval',
                _showJoinGroupDialog,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _groups.isEmpty
            ? _emptyState(
                'No study groups yet',
                'Create the first date and time-slot based group.',
              )
            : _responsiveGrid(
                minTileWidth: 380,
                aspectRatio: 1.10,
                bottom: 20,
                children: [..._groups.map(_groupCard), _createGroupCard()],
              ),
      ],
    );
  }

  Widget _notificationsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader('Notifications', '$_unreadCount unread alerts'),
        _notifications.isEmpty
            ? _emptyState(
                'No notifications',
                'Booking confirmations, group invites, and approval alerts will appear here.',
              )
            : Column(children: _notifications.map(_notificationItem).toList()),
      ],
    );
  }

  Widget _profilePage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'My Profile',
          'Your saved UniSpace account and role details',
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppPalette.accent.withOpacity(0.10),
                AppPalette.accent2.withOpacity(0.08),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppPalette.accent.withOpacity(0.15)),
          ),
          child: Row(
            children: [
              _avatar(widget.user.initials, size: 80, radius: 20),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _heading(widget.user.fullName, size: 22),
                    const SizedBox(height: 4),
                    Text(
                      widget.user.email,
                      style: _body(size: 13, color: AppPalette.text2),
                    ),
                    const SizedBox(height: 8),
                    _roleTag(
                      widget.user.role.emojiLabel,
                      _roleColor(widget.user.role),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 24,
                      children: [
                        _profileMetric('${_bookings.length}', 'Total Bookings'),
                        if (_role == UniRole.student)
                          _profileMetric('${_groups.length}', 'Active Groups'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _sectionHeader('Profile Details'),
        _SurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _profileDetailRow(
                Icons.person_outline_rounded,
                'Full Name',
                widget.user.fullName,
              ),
              const Divider(color: AppPalette.border, height: 18),
              _profileDetailRow(
                Icons.email_outlined,
                'Email Address',
                widget.user.email,
              ),
              const Divider(color: AppPalette.border, height: 18),
              _profileDetailRow(
                Icons.work_outline_rounded,
                'Designation',
                widget.user.role.label,
              ),
              const Divider(color: AppPalette.border, height: 18),
              _profileDetailRow(
                Icons.apartment_outlined,
                'Department',
                _profileValue(widget.user.department),
              ),
              const Divider(color: AppPalette.border, height: 18),
              _profileDetailRow(
                Icons.badge_outlined,
                'ID',
                _profileValue(widget.user.profileId),
              ),
              const Divider(color: AppPalette.border, height: 18),
              _profileDetailRow(
                Icons.phone_outlined,
                'Phone Number',
                _profileValue(widget.user.phone),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _sectionHeader('⚙️ Settings'),
        _SurfaceCard(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              _settingItem('👤', 'Edit Profile', AppPalette.accent),
              _settingItem(
                '🔔',
                'Notification Preferences',
                AppPalette.accent3,
              ),
              _settingItem('🔒', 'Privacy & Security', AppPalette.accent2),
              _settingItem('🌙', 'Appearance', AppPalette.warn),
              _settingItem(
                '🚪',
                'Log Out',
                AppPalette.danger,
                danger: true,
                onTap: widget.onSignOut,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _profileValue(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? 'Not set' : trimmed;
  }

  Widget _profileDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppPalette.text2),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: _body(size: 11, color: AppPalette.text2)),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _body(size: 14, weight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
