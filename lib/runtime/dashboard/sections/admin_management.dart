part of 'package:unispace/app/unispace_runtime.dart';

mixin _AdminManagementSection on _DashboardStateBase {
  Widget _adminUsers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'User Management',
          'Manage all students, teachers, and admins',
        ),
        _users.isEmpty
            ? _emptyState(
                'No users found',
                'Profiles are created automatically after signup.',
              )
            : _userTable(),
      ],
    );
  }

  List<RoomInfo> _filteredAdminRooms() {
    return _rooms.where((room) {
      if (_adminManagedRoomFilter != 'all' &&
          room.id != _adminManagedRoomFilter) {
        return false;
      }
      if (!_matchesBuildingFilter(room.building, _adminManagedBuildingFilter)) {
        return false;
      }
      return true;
    }).toList();
  }

  Widget _adminRoomManagementFilters() {
    final hasFilters =
        _adminManagedRoomFilter != 'all' ||
        _adminManagedBuildingFilter != 'all';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPalette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPalette.border),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          _filterField(
            label: 'Room',
            child: DropdownButtonFormField<String>(
              value: _adminManagedRoomFilter,
              dropdownColor: AppPalette.surface2,
              decoration: _inputDecoration('All Rooms'),
              isExpanded: true,
              items: [
                const DropdownMenuItem(value: 'all', child: Text('All Rooms')),
                ..._rooms.map(
                  (room) => DropdownMenuItem(
                    value: room.id,
                    child: Text(room.name, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
              onChanged: (value) =>
                  setState(() => _adminManagedRoomFilter = value ?? 'all'),
            ),
            width: 220,
          ),
          _filterField(
            label: 'Building',
            child: DropdownButtonFormField<String>(
              value: _adminManagedBuildingFilter,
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
                    child: Text(building, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
              onChanged: (value) =>
                  setState(() => _adminManagedBuildingFilter = value ?? 'all'),
            ),
            width: 200,
          ),
          if (hasFilters)
            InkWell(
              onTap: () => setState(() {
                _adminManagedRoomFilter = 'all';
                _adminManagedBuildingFilter = 'all';
              }),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: AppPalette.warn.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppPalette.warn.withOpacity(0.30)),
                ),
                child: Text(
                  'Clear',
                  style: _body(
                    size: 12,
                    color: AppPalette.warn,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _adminRooms() {
    final filteredRooms = _filteredAdminRooms();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'Room Management',
          'Add/edit rooms and assign teachers to fixed 1-hour time slots',
        ),
        SizedBox(
          width: 220,
          child: _gradientButton(
            '＋ Add Room / Assign Teacher',
            () => _showRoomDialog(),
          ),
        ),
        const SizedBox(height: 16),
        if (_rooms.isNotEmpty) _adminRoomManagementFilters(),
        _rooms.isEmpty
            ? _emptyState(
                'No rooms found',
                'Add rooms to start seat-based booking.',
              )
            : filteredRooms.isEmpty
            ? _emptyState(
                'No rooms match these filters',
                'Clear filters or choose another room/building.',
              )
            : _roomGrid(filteredRooms, adminMode: true),
      ],
    );
  }

  Widget _adminEventsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeader(
          'University Events 📅',
          'Manage upcoming university programmes, schedules, places, and guest lists.',
        ),
        SizedBox(
          width: 200,
          child: _gradientButton('＋ Add New Event', () => _showEventDialog()),
        ),
        const SizedBox(height: 20),
        _events.isEmpty
            ? _emptyState(
                'No upcoming events found',
                'Add university programmes or events to let teachers and students view them.',
              )
            : ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _events.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final event = _events[index];
                  return _adminEventCard(event);
                },
              ),
      ],
    );
  }

  Widget _adminEventCard(EventInfo event) {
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
                  color: AppPalette.accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppPalette.accent.withOpacity(0.30),
                  ),
                ),
                child: Text(
                  'Event',
                  style: _body(
                    size: 11,
                    color: AppPalette.accent,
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
          const Divider(color: AppPalette.border, height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.edit_rounded,
                  color: AppPalette.accent,
                  size: 20,
                ),
                onPressed: () => _showEventDialog(event: event),
                tooltip: 'Edit Event',
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppPalette.danger,
                  size: 20,
                ),
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: AppPalette.surface,
                      title: Text(
                        'Delete Event',
                        style: _body(size: 16, weight: FontWeight.bold),
                      ),
                      content: Text(
                        'Are you sure you want to delete this event? This action cannot be undone.',
                        style: _body(size: 14),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: Text(
                            'Cancel',
                            style: _body(color: AppPalette.text2),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            _runAction(
                              () => _repo.deleteEvent(event.id),
                              '🗑️ Event deleted successfully',
                            );
                          },
                          child: Text(
                            'Delete',
                            style: _body(
                              color: AppPalette.danger,
                              weight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                tooltip: 'Delete Event',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _eventDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppPalette.accent2),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: _body(size: 12, color: AppPalette.text2),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Future<void> _showEventDialog({EventInfo? event}) async {
    final name = TextEditingController(text: event?.name ?? '');
    final description = TextEditingController(text: event?.description ?? '');
    final place = TextEditingController(text: event?.place ?? '');
    final duration = TextEditingController(text: event?.duration ?? '');
    final guests = TextEditingController(text: event?.guests ?? '');
    DateTime selectedDate = event != null
        ? DateTime.tryParse(event.date) ?? DateTime.now()
        : DateTime.now();

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            backgroundColor: AppPalette.surface,
            title: Text(
              event == null ? 'Add University Event' : 'Edit University Event',
              style: _body(size: 18, weight: FontWeight.w800),
            ),
            content: SizedBox(
              width: 500,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Event Name *'),
                    _textInput(name, 'e.g. Annual Convocation 2026'),
                    const SizedBox(height: 12),
                    _fieldLabel('Description'),
                    TextField(
                      controller: description,
                      maxLines: 3,
                      style: _body(size: 14),
                      decoration: _inputDecoration(
                        'e.g. Details about the convocation program...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Date *'),
                              InkWell(
                                onTap: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: selectedDate,
                                    firstDate: DateTime.now().subtract(
                                      const Duration(days: 30),
                                    ),
                                    lastDate: DateTime.now().add(
                                      const Duration(days: 365),
                                    ),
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
                                    setModalState(() => selectedDate = picked);
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 13,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppPalette.surface2,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppPalette.border,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _dateDisplay(_isoDate(selectedDate)),
                                        style: _body(size: 14),
                                      ),
                                      const Icon(
                                        Icons.calendar_today_rounded,
                                        size: 16,
                                        color: AppPalette.text2,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Duration *'),
                              _textInput(duration, 'e.g. 3 Hours or 10am-1pm'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _fieldLabel('Place / Location *'),
                    _textInput(place, 'e.g. Main Auditorium'),
                    const SizedBox(height: 12),
                    _fieldLabel('Guests / Speakers'),
                    _textInput(guests, 'e.g. Dr. John Doe, Prof. Jane Smith'),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Cancel', style: _body(color: AppPalette.text2)),
              ),
              TextButton(
                onPressed: () {
                  if (name.text.trim().isEmpty ||
                      place.text.trim().isEmpty ||
                      duration.text.trim().isEmpty) {
                    _showToast('⚠️ Please fill all required fields');
                    return;
                  }
                  Navigator.of(context).pop();
                  if (event == null) {
                    _runAction(
                      () => _repo.addEvent(
                        name: name.text.trim(),
                        description: description.text.trim(),
                        date: selectedDate,
                        place: place.text.trim(),
                        duration: duration.text.trim(),
                        guests: guests.text.trim(),
                      ),
                      '🎉 Event added successfully!',
                    );
                  } else {
                    _runAction(
                      () => _repo.updateEvent(
                        id: event.id,
                        name: name.text.trim(),
                        description: description.text.trim(),
                        date: selectedDate,
                        place: place.text.trim(),
                        duration: duration.text.trim(),
                        guests: guests.text.trim(),
                      ),
                      '✏️ Event updated successfully!',
                    );
                  }
                },
                child: Text(
                  event == null ? 'Add Event' : 'Save Changes',
                  style: _body(
                    color: AppPalette.accent,
                    weight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
