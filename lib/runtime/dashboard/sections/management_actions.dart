part of 'package:unispace/app/unispace_runtime.dart';

mixin _ManagementActionsSection on _DashboardStateBase {
  Future<void> _showRoomDialog({RoomInfo? room}) async {
    final name = TextEditingController(text: room?.name ?? '');
    final building = TextEditingController(text: room?.building ?? '');
    final floor = TextEditingController(text: room?.floor.toString() ?? '1');
    final seats = TextEditingController(
      text: room?.capacity.toString() ?? '20',
    );
    final facilities = TextEditingController(
      text: room == null
          ? 'WiFi, Whiteboard, AC'
          : room.tags
                .map((t) => t.replaceAll(RegExp(r'^[^A-Za-z]+'), ''))
                .join(', '),
    );
    String? selectedTeacherId = _teachers.isNotEmpty
        ? _teachers.first.id
        : null;
    DateTime selectedDate = DateTime.now();
    final selectedSlots = <String>{};
    Future<List<SlotAvailability>>? slotFuture = room == null
        ? null
        : _repo.fetchSlotAvailability(roomId: room.id, date: selectedDate);

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          Widget slotPicker() {
            if (room == null) {
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: fixedTeacherSlots.entries.map((entry) {
                  final selected = selectedSlots.contains(entry.key);
                  return InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => setModalState(
                      () => selected
                          ? selectedSlots.remove(entry.key)
                          : selectedSlots.add(entry.key),
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppPalette.accent.withOpacity(0.18)
                            : AppPalette.surface2,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? AppPalette.accent
                              : AppPalette.border,
                        ),
                      ),
                      child: Text(
                        entry.value,
                        style: _body(
                          size: 12,
                          color: selected
                              ? AppPalette.accent
                              : AppPalette.text2,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }
            return FutureBuilder<List<SlotAvailability>>(
              future: slotFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting)
                  return const Padding(
                    padding: EdgeInsets.all(18),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppPalette.accent,
                      ),
                    ),
                  );
                if (snapshot.hasError)
                  return _emptyState(
                    'Slot status not loaded',
                    _friendlyError(snapshot.error!),
                  );
                final slots = snapshot.data ?? const <SlotAvailability>[];
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: slots.map((slot) {
                    final selected = selectedSlots.contains(slot.slotKey);
                    return SizedBox(
                      width: 250,
                      child: _slotAvailabilityCard(
                        slot,
                        selected: selected,
                        forAdmin: true,
                        onTap: slot.adminSelectable
                            ? () => setModalState(
                                () => selected
                                    ? selectedSlots.remove(slot.slotKey)
                                    : selectedSlots.add(slot.slotKey),
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                );
              },
            );
          }

          return AlertDialog(
            backgroundColor: AppPalette.surface,
            title: Text(
              room == null
                  ? 'Add Room / Assign Teacher'
                  : 'Edit Room / Assign Teacher',
              style: _body(size: 18, weight: FontWeight.w800),
            ),
            content: SizedBox(
              width: 620,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Room Details'),
                    _textInput(name, 'Room name'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _textInput(building, 'Building / Block'),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 110,
                          child: _textInput(
                            floor,
                            'Floor',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        SizedBox(
                          width: 130,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: _textInput(
                              seats,
                              'Seats',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _textInput(facilities, 'Facilities comma separated'),
                    const SizedBox(height: 22),
                    _fieldLabel('Optional Admin-Assigned Teacher Booking'),
                    if (_teachers.isEmpty)
                      _fakeInput(
                        'No signed-up Teacher users found. Create a teacher account first.',
                        muted: true,
                      )
                    else
                      DropdownButtonFormField<String>(
                        value: selectedTeacherId,
                        dropdownColor: AppPalette.surface2,
                        decoration: _inputDecoration('Select teacher'),
                        items: _teachers
                            .map(
                              (t) => DropdownMenuItem(
                                value: t.id,
                                child: Text(
                                  '${t.fullName} • ${t.email}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setModalState(() => selectedTeacherId = v),
                      ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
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
                        if (picked != null)
                          setModalState(() {
                            selectedDate = picked;
                            selectedSlots.clear();
                            slotFuture = room == null
                                ? null
                                : _repo.fetchSlotAvailability(
                                    roomId: room.id,
                                    date: selectedDate,
                                  );
                          });
                      },
                      child: _fakeInput(
                        'Assigned Date: ${_isoDate(selectedDate)} (Recurs every ${_dowName(selectedDate.weekday % 7)})',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Select one or multiple fixed slots. Red/grey slots are not selectable.',
                      style: _body(
                        size: 12,
                        color: AppPalette.text2,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    slotPicker(),
                    const SizedBox(height: 10),
                    Text(
                      'Conflict rule: same room + same day-of-week + same slot cannot be assigned twice. Student-booked slots on the next occurrence are protected.',
                      style: _body(size: 11, color: AppPalette.warn),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              _outlineButton('Close', () => Navigator.pop(context)),
              _gradientButton(room == null ? 'Save Room' : 'Save Changes', () {
                Navigator.pop(context);
                final list = facilities.text
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();
                _runAction(
                  () async {
                    final roomId = room == null
                        ? await _repo.addRoom(
                            name: name.text.trim(),
                            building: building.text.trim(),
                            floor: int.tryParse(floor.text) ?? 1,
                            totalSeats: int.tryParse(seats.text) ?? 20,
                            facilities: list,
                          )
                        : room.id;
                    if (room != null) {
                      await _repo.updateRoom(
                        room,
                        name: name.text.trim(),
                        building: building.text.trim(),
                        floor: int.tryParse(floor.text),
                        totalSeats: int.tryParse(seats.text),
                        facilities: list,
                      );
                    }
                    if (selectedTeacherId != null && selectedSlots.isNotEmpty) {
                      await _repo.assignTeacherRoom(
                        roomId: roomId,
                        teacherId: selectedTeacherId!,
                        date: selectedDate,
                        slots: selectedSlots.toList(),
                      );
                    }
                  },
                  selectedTeacherId != null && selectedSlots.isNotEmpty
                      ? '✅ Room saved and teacher booking assigned!'
                      : '✅ Room saved!',
                );
              }),
            ],
          );
        },
      ),
    );
    name.dispose();
    building.dispose();
    floor.dispose();
    seats.dispose();
    facilities.dispose();
  }

  Future<void> _showUserDialog(UserProfile user) async {
    String status = user.status;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          backgroundColor: AppPalette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppPalette.border),
          ),
          title: Text(
            'Edit User',
            style: _body(size: 18, weight: FontWeight.w800),
          ),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.fullName, style: _body(weight: FontWeight.w800)),
                Text(
                  user.email,
                  style: _body(size: 12, color: AppPalette.text2),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: status,
                  dropdownColor: AppPalette.surface2,
                  decoration: _inputDecoration('Status'),
                  items: const [
                    DropdownMenuItem(value: 'active', child: Text('Active')),
                    DropdownMenuItem(
                      value: 'inactive',
                      child: Text('Inactive'),
                    ),
                  ],
                  onChanged: (v) => setModalState(() => status = v ?? status),
                ),
                const SizedBox(height: 20),
                if (user.role == UniRole.admin)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppPalette.warn.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppPalette.warn.withOpacity(0.30),
                      ),
                    ),
                    child: Text(
                      'Admin accounts cannot be deleted from this screen.',
                      style: _body(
                        size: 12,
                        color: AppPalette.warn,
                        weight: FontWeight.w700,
                      ),
                    ),
                  )
                else
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      _confirmDeleteUser(user);
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: AppPalette.danger.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppPalette.danger.withOpacity(0.30),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            color: AppPalette.danger,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Delete User Activity',
                            style: _body(
                              size: 13,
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
          actions: [
            _outlineButton('Close', () => Navigator.pop(context)),
            _gradientButton('Save', () {
              Navigator.pop(context);
              _runAction(
                () => _repo.updateUserRoleStatus(user.id, user.role, status),
                '✅ User updated!',
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteUser(UserProfile user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.75),
      builder: (context) => AlertDialog(
        backgroundColor: AppPalette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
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
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Delete User',
              style: _body(size: 18, weight: FontWeight.w800),
            ),
          ],
        ),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to permanently delete this user?',
                style: _body(size: 14, color: AppPalette.text2, height: 1.5),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppPalette.surface2,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppPalette.border),
                ),
                child: Row(
                  children: [
                    _avatar(user.initials, size: 38, radius: 10),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName,
                            style: _body(size: 14, weight: FontWeight.w700),
                          ),
                          Text(
                            user.email,
                            style: _body(size: 12, color: AppPalette.text2),
                          ),
                          const SizedBox(height: 4),
                          _roleTag(user.role.label, _roleColor(user.role)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppPalette.danger.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppPalette.danger.withOpacity(0.20),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: AppPalette.danger,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'This action will delete the user profile, all their bookings, and notifications. This cannot be undone.',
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
        ),
        actions: [
          _outlineButton('Cancel', () => Navigator.pop(context, false)),
          InkWell(
            onTap: () => Navigator.pop(context, true),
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
    if (confirmed == true) {
      _runAction(
        () => _repo.deleteUser(user.id),
        '✅ User "${user.fullName}" deleted successfully',
      );
    }
  }
}
