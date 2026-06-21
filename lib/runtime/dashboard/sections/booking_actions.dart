part of 'package:unispace/app/unispace_runtime.dart';

mixin _BookingActionsSection on _DashboardStateBase {
  Future<void> _openBooking(RoomInfo room) async {
    if (_role != UniRole.student && _role != UniRole.teacher) return;
    final isTeacher = _role == UniRole.teacher;
    DateTime selectedDate = DateTime.now();
    String? selectedSlot;
    Future<List<SlotAvailability>> slotFuture = _repo.fetchSlotAvailability(
      roomId: room.id,
      date: selectedDate,
    );
    final purposeController = TextEditingController();

    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.75),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.all(18),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: _SurfaceCard(
                  padding: const EdgeInsets.all(28),
                  borderColor: AppPalette.accent.withOpacity(0.22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _heading('📍 ${room.name}', size: 18),
                          ),
                          _iconAction(
                            '✕',
                            onTap: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isTeacher
                            ? 'Book the full room slot for a selected date. Existing student bookings in that slot will be cancelled.'
                            : 'Seat availability is calculated separately for this room, date and time slot.',
                        style: _body(size: 12, color: AppPalette.text2),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppPalette.surface2,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            _miniInfo('Room Capacity', '${room.capacity}'),
                            _miniInfo(
                              'Availability',
                              isTeacher ? 'Full Slot' : 'Slot Based',
                              color: AppPalette.accent3,
                              small: true,
                            ),
                            _miniInfo(
                              'Location',
                              room.location,
                              color: AppPalette.text2,
                              small: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _fieldLabel('Date'),
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(
                              const Duration(days: 45),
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
                            setModalState(() {
                              selectedDate = picked;
                              selectedSlot = null;
                              slotFuture = _repo.fetchSlotAvailability(
                                roomId: room.id,
                                date: selectedDate,
                              );
                            });
                          }
                        },
                        child: _fakeInput(_isoDate(selectedDate)),
                      ),
                      const SizedBox(height: 16),
                      _fieldLabel('Select Time Slot'),
                      FutureBuilder<List<SlotAvailability>>(
                        future: slotFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Padding(
                              padding: EdgeInsets.all(24),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppPalette.accent,
                                ),
                              ),
                            );
                          }
                          if (snapshot.hasError) {
                            return _emptyState(
                              'Could not load slot availability',
                              _friendlyError(snapshot.error!),
                            );
                          }
                          final slots =
                              snapshot.data ?? const <SlotAvailability>[];
                          if (slots.isEmpty)
                            return _emptyState(
                              'No slots available',
                              'The fixed 8 AM to 4 PM slots are not configured for this room.',
                            );
                          return ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 360),
                            child: SingleChildScrollView(
                              child: LayoutBuilder(
                                builder: (context, c) {
                                  final twoCols = c.maxWidth > 520;
                                  return Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: slots.map((slot) {
                                      final selected =
                                          selectedSlot == slot.slotKey;
                                      final ended = _slotHasEnded(
                                        selectedDate,
                                        slot,
                                      );
                                      final selectable =
                                          !ended &&
                                          (isTeacher
                                              ? slot.teacherSelectable
                                              : slot.studentSelectable);
                                      final width = twoCols
                                          ? (c.maxWidth - 10) / 2
                                          : c.maxWidth;
                                      return SizedBox(
                                        width: width,
                                        child: _slotAvailabilityCard(
                                          slot,
                                          selected: selected,
                                          forAdmin: false,
                                          onTap: selectable
                                              ? () => setModalState(
                                                  () => selectedSlot =
                                                      slot.slotKey,
                                                )
                                              : null,
                                        ),
                                      );
                                    }).toList(),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      _fieldLabel(
                        isTeacher ? 'Purpose / Class Details' : 'Purpose',
                      ),
                      _textInput(
                        purposeController,
                        'e.g. DSA group study, exam prep…',
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _outlineButton(
                              'Cancel',
                              () => Navigator.of(context).pop(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _gradientButton('Confirm Booking ✓', () async {
                              if (selectedSlot == null) {
                                _showToast(
                                  '⚠️ Select an available time slot first.',
                                );
                                return;
                              }
                              final parts = selectedSlot!.split('|');
                              Navigator.of(context).pop();
                              try {
                                final purpose =
                                    purposeController.text.trim().isEmpty
                                    ? (isTeacher
                                          ? 'Teacher room booking'
                                          : 'Study')
                                    : purposeController.text.trim();
                                if (isTeacher) {
                                  await _repo.bookTeacherRoomSlot(
                                    roomId: room.id,
                                    date: selectedDate,
                                    startTime: parts[0],
                                    endTime: parts[1],
                                    purpose: purpose,
                                  );
                                  await _loadAll(silent: true);
                                  _showToast(
                                    'Room slot booked. Students in this slot were notified if cancelled.',
                                  );
                                } else {
                                  final slip = await _repo.bookSeat(
                                    roomId: room.id,
                                    date: selectedDate,
                                    startTime: parts[0],
                                    endTime: parts[1],
                                    purpose: purpose,
                                  );
                                  await _loadAll(silent: true);
                                  if (mounted) _showBookingSlip(slip);
                                }
                              } catch (e) {
                                _showToast('⚠️ ${_friendlyError(e)}');
                              }
                            }),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    purposeController.dispose();
  }

  Future<void> _showBookingSlip(BookingSlipInfo slip) async {
    _showToast('✅ Booking confirmed! Slip generated.');
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: _SurfaceCard(
            padding: const EdgeInsets.all(24),
            borderColor: AppPalette.accent3.withOpacity(0.35),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppPalette.accent3.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text('✅', style: TextStyle(fontSize: 22)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _heading('Booking Confirmed', size: 20),
                          Text(
                            'Your booking slip is ready.',
                            style: _body(size: 12, color: AppPalette.text2),
                          ),
                        ],
                      ),
                    ),
                    _iconAction('✕', onTap: () => Navigator.pop(context)),
                  ],
                ),
                const SizedBox(height: 18),
                _slipRow('Booking ID', slip.slipNumber),
                _slipRow(
                  'Student',
                  '${slip.studentName} • ${slip.studentEmail}',
                ),
                _slipRow('Room', '${slip.roomName} • ${slip.roomLocation}'),
                _slipRow('Date', _dateDisplay(slip.date)),
                _slipRow('Time', slip.timeSlot),
                _slipRow('Seat', 'Seat ${slip.seatNumber}'),
                _slipRow('Status', _statusLabel(slip.status)),
                _slipRow('Created', _dateDisplay(slip.createdAt)),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _outlineButton('View My Bookings', () {
                        Navigator.pop(context);
                        _navigate('bookings');
                      }),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _gradientButton('Back to Home', () {
                        Navigator.pop(context);
                        _navigate('home');
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _slipRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: _body(
              size: 12,
              color: AppPalette.text2,
              weight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: _body(
              size: 13,
              color: AppPalette.text,
              weight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
