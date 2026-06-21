part of 'package:unispace/app/unispace_runtime.dart';

mixin _GroupActionsSection on _DashboardStateBase {
  Future<void> _showCreateGroupDialog() async {
    final name = TextEditingController();
    final description = TextEditingController();
    final maxMembers = TextEditingController(text: '10');
    String? roomId = _rooms.isNotEmpty ? _rooms.first.id : null;
    DateTime selectedDate = DateTime.now();
    String selectedSlot = fixedTeacherSlots.keys.first;
    Future<List<SlotAvailability>>? slotFuture = roomId == null
        ? null
        : _repo.fetchSlotAvailability(roomId: roomId!, date: selectedDate);

    Widget slotPicker(StateSetter setModalState) {
      if (roomId == null) {
        return _slotChoiceWrap(
          availability: const [],
          selectedSlot: selectedSlot,
          onSelect: (slot) => setModalState(() => selectedSlot = slot),
          showUnchecked: true,
        );
      }
      return FutureBuilder<List<SlotAvailability>>(
        future: slotFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(18),
              child: Center(
                child: CircularProgressIndicator(color: AppPalette.accent),
              ),
            );
          }
          if (snapshot.hasError)
            return _emptyState(
              'Slot status not loaded',
              _friendlyError(snapshot.error!),
            );
          return _slotChoiceWrap(
            availability: snapshot.data ?? const [],
            selectedSlot: selectedSlot,
            onSelect: (slot) => setModalState(() => selectedSlot = slot),
          );
        },
      );
    }

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final slotParts = selectedSlot.split('|');
          return AlertDialog(
            backgroundColor: AppPalette.surface,
            title: Text(
              'Create Study Group',
              style: _body(size: 18, weight: FontWeight.w800),
            ),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _textInput(name, 'Group name'),
                    const SizedBox(height: 12),
                    _textInput(description, 'Description'),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      value: roomId,
                      dropdownColor: AppPalette.surface2,
                      decoration: _inputDecoration('Room'),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('No room selected'),
                        ),
                        ..._rooms.map(
                          (r) => DropdownMenuItem<String?>(
                            value: r.id,
                            child: Text(
                              r.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) => setModalState(() {
                        roomId = v;
                        slotFuture = roomId == null
                            ? null
                            : _repo.fetchSlotAvailability(
                                roomId: roomId!,
                                date: selectedDate,
                              );
                      }),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (picked != null)
                          setModalState(() {
                            selectedDate = picked;
                            slotFuture = roomId == null
                                ? null
                                : _repo.fetchSlotAvailability(
                                    roomId: roomId!,
                                    date: selectedDate,
                                  );
                          });
                      },
                      child: _fakeInput(
                        'Date: ${_dateDisplay(_isoDate(selectedDate))}',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Time slot availability',
                      style: _body(size: 13, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    if (roomId == null)
                      Text(
                        'Select a room and date to check teacher/admin blocked slots.',
                        style: _body(size: 12, color: AppPalette.warn),
                      ),
                    if (roomId == null) const SizedBox(height: 8),
                    slotPicker(setModalState),
                    const SizedBox(height: 12),
                    TextField(
                      controller: maxMembers,
                      keyboardType: TextInputType.number,
                      style: _body(),
                      decoration: _inputDecoration('Maximum members'),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Selected slot: ${fixedTeacherSlots[selectedSlot]}',
                      style: _body(
                        size: 12,
                        color: AppPalette.accent3,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              _outlineButton('Close', () => Navigator.pop(context)),
              _gradientButton('Create', () {
                final groupName = name.text.trim();
                final max = int.tryParse(maxMembers.text.trim()) ?? 10;
                if (groupName.isEmpty) {
                  _showToast('⚠️ Group name is required');
                  return;
                }
                if (max < 2) {
                  _showToast('⚠️ Minimum 2 members required');
                  return;
                }
                Navigator.pop(context);
                _runAction(
                  () => _repo.createGroup(
                    name: groupName,
                    description: description.text.trim().isEmpty
                        ? 'Group Study Session'
                        : description.text.trim(),
                    roomId: roomId,
                    date: selectedDate,
                    startTime: slotParts[0],
                    endTime: slotParts[1],
                    maxMembers: max,
                  ),
                  '✅ Study group created. You are the admin.',
                );
              }),
            ],
          );
        },
      ),
    );
    name.dispose();
    description.dispose();
    maxMembers.dispose();
  }

  Future<void> _showEditGroupDialog(StudyGroupInfo group) async {
    final name = TextEditingController(text: group.name);
    final description = TextEditingController(text: group.description);
    final maxMembers = TextEditingController(text: group.maxMembers.toString());
    String? roomId = group.roomId;
    DateTime selectedDate = DateTime.tryParse(group.date) ?? DateTime.now();
    String selectedSlot = fixedTeacherSlots.entries
        .firstWhere(
          (e) => e.value == group.timeSlot,
          orElse: () => fixedTeacherSlots.entries.first,
        )
        .key;
    Future<List<SlotAvailability>>? slotFuture = roomId == null
        ? null
        : _repo.fetchSlotAvailability(roomId: roomId!, date: selectedDate);

    Widget slotPicker(StateSetter setModalState) {
      if (roomId == null) {
        return _slotChoiceWrap(
          availability: const [],
          selectedSlot: selectedSlot,
          onSelect: (slot) => setModalState(() => selectedSlot = slot),
          showUnchecked: true,
        );
      }
      return FutureBuilder<List<SlotAvailability>>(
        future: slotFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(18),
              child: Center(
                child: CircularProgressIndicator(color: AppPalette.accent),
              ),
            );
          }
          if (snapshot.hasError)
            return _emptyState(
              'Slot status not loaded',
              _friendlyError(snapshot.error!),
            );
          return _slotChoiceWrap(
            availability: snapshot.data ?? const [],
            selectedSlot: selectedSlot,
            onSelect: (slot) => setModalState(() => selectedSlot = slot),
          );
        },
      );
    }

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final slotParts = selectedSlot.split('|');
          return AlertDialog(
            backgroundColor: AppPalette.surface,
            title: Text(
              'Edit Study Group',
              style: _body(size: 18, weight: FontWeight.w800),
            ),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _textInput(name, 'Group name'),
                    const SizedBox(height: 12),
                    _textInput(description, 'Description'),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      value: roomId,
                      dropdownColor: AppPalette.surface2,
                      decoration: _inputDecoration('Room'),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('No room selected'),
                        ),
                        ..._rooms.map(
                          (r) => DropdownMenuItem<String?>(
                            value: r.id,
                            child: Text(
                              r.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) => setModalState(() {
                        roomId = v;
                        slotFuture = roomId == null
                            ? null
                            : _repo.fetchSlotAvailability(
                                roomId: roomId!,
                                date: selectedDate,
                              );
                      }),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now().subtract(
                            const Duration(days: 1),
                          ),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (picked != null)
                          setModalState(() {
                            selectedDate = picked;
                            slotFuture = roomId == null
                                ? null
                                : _repo.fetchSlotAvailability(
                                    roomId: roomId!,
                                    date: selectedDate,
                                  );
                          });
                      },
                      child: _fakeInput(
                        'Date: ${_dateDisplay(_isoDate(selectedDate))}',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Time slot availability',
                      style: _body(size: 13, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    slotPicker(setModalState),
                    const SizedBox(height: 12),
                    TextField(
                      controller: maxMembers,
                      keyboardType: TextInputType.number,
                      style: _body(),
                      decoration: _inputDecoration('Maximum members'),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              _outlineButton('Close', () => Navigator.pop(context)),
              _gradientButton('Save', () {
                final groupName = name.text.trim();
                final max =
                    int.tryParse(maxMembers.text.trim()) ?? group.maxMembers;
                if (groupName.isEmpty) {
                  _showToast('⚠️ Group name is required');
                  return;
                }
                if (max < group.memberCount) {
                  _showToast(
                    '⚠️ Maximum members cannot be less than current members',
                  );
                  return;
                }
                Navigator.pop(context);
                _runAction(
                  () => _repo.updateGroup(
                    groupId: group.id,
                    name: groupName,
                    description: description.text.trim().isEmpty
                        ? 'Group Study Session'
                        : description.text.trim(),
                    roomId: roomId,
                    date: selectedDate,
                    startTime: slotParts[0],
                    endTime: slotParts[1],
                    maxMembers: max,
                  ),
                  '✅ Study group updated.',
                );
              }),
            ],
          );
        },
      ),
    );
    name.dispose();
    description.dispose();
    maxMembers.dispose();
  }

  Future<void> _confirmDeleteGroup(StudyGroupInfo group) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppPalette.surface,
        title: Text(
          'Delete Study Group?',
          style: _body(size: 18, weight: FontWeight.w800),
        ),
        content: Text(
          'This will remove "${group.name}" from active groups and notify approved members.',
          style: _body(color: AppPalette.text2, height: 1.5),
        ),
        actions: [
          _outlineButton('Cancel', () => Navigator.pop(context, false)),
          _gradientButton('Delete', () => Navigator.pop(context, true)),
        ],
      ),
    );
    if (confirmed != true) return;
    _runAction(() => _repo.deleteGroup(group.id), '✅ Study group removed.');
  }

  Widget _slotChoiceWrap({
    required List<SlotAvailability> availability,
    required String selectedSlot,
    required ValueChanged<String> onSelect,
    bool showUnchecked = false,
  }) {
    SlotAvailability? availabilityFor(String key) {
      for (final a in availability) {
        if (a.slotKey == key) return a;
      }
      return null;
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: fixedTeacherSlots.entries.map((entry) {
        final a = availabilityFor(entry.key);
        final isBlocked = a?.isBlockedByAdmin ?? false;
        final isFull = a?.isFullyBooked ?? false;
        final selectable = !isBlocked && !isFull;
        final selected = selectedSlot == entry.key;
        final color = isBlocked
            ? AppPalette.danger
            : isFull
            ? AppPalette.warn
            : selected
            ? AppPalette.accent
            : AppPalette.accent3;
        final label = showUnchecked
            ? 'Not checked'
            : (a?.statusLabel ?? 'Available');
        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: selectable ? () => onSelect(entry.key) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 220,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(
                isBlocked
                    ? 0.18
                    : selected
                    ? 0.18
                    : 0.10,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: color.withOpacity(isBlocked || selected ? 0.70 : 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.value,
                        style: _body(
                          size: 12,
                          color: AppPalette.text,
                          weight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (selected)
                      const Text(
                        '✓',
                        style: TextStyle(
                          color: AppPalette.accent3,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    if (isBlocked)
                      const Text(
                        ' ⛔',
                        style: TextStyle(color: AppPalette.danger),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _body(size: 11, color: color, weight: FontWeight.w700),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _showJoinGroupDialog() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppPalette.surface,
        title: Text(
          'Join by Request',
          style: _body(size: 18, weight: FontWeight.w800),
        ),
        content: Text(
          'Students now join a study group by opening a group card and sending a request with Name, Contact Number, Batch, and Department. The group admin must approve before the student becomes a member.',
          style: _body(color: AppPalette.text2, height: 1.5),
        ),
        actions: [_gradientButton('Got it', () => Navigator.pop(context))],
      ),
    );
  }

  Future<void> _showJoinRequestDialog(StudyGroupInfo group) async {
    final name = TextEditingController(text: widget.user.fullName);
    final contact = TextEditingController();
    final batch = TextEditingController();
    final department = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppPalette.surface,
        title: Text(
          'Request to Join',
          style: _body(size: 18, weight: FontWeight.w800),
        ),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group.name,
                  style: _body(
                    size: 14,
                    color: AppPalette.accent,
                    weight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                _textInput(name, 'Name'),
                const SizedBox(height: 12),
                _textInput(contact, 'Contact Number'),
                const SizedBox(height: 12),
                _textInput(batch, 'Batch'),
                const SizedBox(height: 12),
                _textInput(department, 'Department'),
              ],
            ),
          ),
        ),
        actions: [
          _outlineButton('Close', () => Navigator.pop(context)),
          _gradientButton('Send Request', () {
            if ([
              name,
              contact,
              batch,
              department,
            ].any((c) => c.text.trim().isEmpty)) {
              _showToast('⚠️ Please fill all request fields');
              return;
            }
            Navigator.pop(context);
            _runAction(
              () => _repo.requestToJoinGroup(
                groupId: group.id,
                name: name.text.trim(),
                contact: contact.text.trim(),
                batch: batch.text.trim(),
                department: department.text.trim(),
              ),
              '✅ Join request sent to group admin.',
            );
          }),
        ],
      ),
    );
    name.dispose();
    contact.dispose();
    batch.dispose();
    department.dispose();
  }

  Future<void> _showMembersSheet(StudyGroupInfo group) async {
    final userMap = {for (final u in _users) u.id: u};
    final status = await _repo.groupUserStatus(group.id);
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: _SurfaceCard(
            padding: const EdgeInsets.all(22),
            child: FutureBuilder<List<GroupMemberInfo>>(
              future: _repo.fetchGroupMembers(group.id, userMap),
              builder: (context, snapshot) {
                final members = snapshot.data ?? const <GroupMemberInfo>[];
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _heading('Group Members', size: 20),
                        const Spacer(),
                        _iconAction('✕', onTap: () => Navigator.pop(context)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${group.name} • ${group.memberCount}/${group.maxMembers} joined',
                      style: _body(size: 12, color: AppPalette.text2),
                    ),
                    const SizedBox(height: 16),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(18),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (members.isEmpty)
                      _emptyState(
                        'No members found',
                        'Approved members will appear here.',
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 520),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: members.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final m = members[index];
                            return _SurfaceCard(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _avatar(
                                    _initials(m.name),
                                    size: 42,
                                    radius: 12,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                m.name,
                                                style: _body(
                                                  weight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            _statusPill(
                                              m.isAdmin ? 'Admin' : 'Member',
                                              m.isAdmin
                                                  ? AppPalette.accent
                                                  : AppPalette.accent3,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Contact: ${m.contact}',
                                          style: _body(
                                            size: 12,
                                            color: AppPalette.text2,
                                          ),
                                        ),
                                        Text(
                                          'Batch: ${m.batch}',
                                          style: _body(
                                            size: 12,
                                            color: AppPalette.text2,
                                          ),
                                        ),
                                        Text(
                                          'Department: ${m.department}',
                                          style: _body(
                                            size: 12,
                                            color: AppPalette.text2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (status == 'admin' && !m.isAdmin)
                                    _actionButton(
                                      'Remove',
                                      AppPalette.danger,
                                      () {
                                        Navigator.pop(context);
                                        _runAction(
                                          () => _repo.removeGroupMember(
                                            groupId: group.id,
                                            memberUserId: m.userId,
                                          ),
                                          '✅ Member removed.',
                                        );
                                      },
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showJoinRequestsSheet(StudyGroupInfo group) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: _SurfaceCard(
            padding: const EdgeInsets.all(22),
            child: FutureBuilder<List<GroupJoinRequestInfo>>(
              future: _repo.fetchGroupJoinRequests(group.id),
              builder: (context, snapshot) {
                final requests =
                    (snapshot.data ?? const <GroupJoinRequestInfo>[])
                        .where((r) => r.status == 'pending')
                        .toList();
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _heading('Join Requests', size: 20),
                        const Spacer(),
                        _iconAction('✕', onTap: () => Navigator.pop(context)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      group.name,
                      style: _body(size: 12, color: AppPalette.text2),
                    ),
                    const SizedBox(height: 16),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(18),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (requests.isEmpty)
                      _emptyState(
                        'No pending requests',
                        'New requests will appear here instantly.',
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 520),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: requests.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final r = requests[index];
                            return _SurfaceCard(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      _avatar(
                                        _initials(r.name),
                                        size: 42,
                                        radius: 12,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              r.name,
                                              style: _body(
                                                weight: FontWeight.w800,
                                              ),
                                            ),
                                            Text(
                                              _relativeTime(r.requestedAt),
                                              style: _body(
                                                size: 11,
                                                color: AppPalette.text3,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      _statusPill('Pending', AppPalette.warn),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Contact: ${r.contact}',
                                    style: _body(
                                      size: 12,
                                      color: AppPalette.text2,
                                    ),
                                  ),
                                  Text(
                                    'Batch: ${r.batch}',
                                    style: _body(
                                      size: 12,
                                      color: AppPalette.text2,
                                    ),
                                  ),
                                  Text(
                                    'Department: ${r.department}',
                                    style: _body(
                                      size: 12,
                                      color: AppPalette.text2,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      _actionButton(
                                        '✅ Approve',
                                        AppPalette.accent3,
                                        () {
                                          Navigator.pop(context);
                                          _runAction(
                                            () =>
                                                _repo.approveGroupRequest(r.id),
                                            '✅ Request approved.',
                                          );
                                        },
                                      ),
                                      _actionButton(
                                        '✕ Reject',
                                        AppPalette.danger,
                                        () {
                                          Navigator.pop(context);
                                          _runAction(
                                            () =>
                                                _repo.rejectGroupRequest(r.id),
                                            '✕ Request rejected.',
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
