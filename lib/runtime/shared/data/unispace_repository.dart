part of 'package:unispace/app/unispace_runtime.dart';

class UniSpaceRepository {
  final SupabaseClient client;
  UniSpaceRepository(this.client);

  String get currentUserId => client.auth.currentUser!.id;

  Future<List<RoomInfo>> fetchRooms() async {
    final rows = await client.from('rooms').select().order('name');
    return (rows as List)
        .map((e) => RoomInfo.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<UserProfile>> fetchUsers() async {
    final rows = await client.from('profiles').select().order('full_name');
    return (rows as List)
        .map((e) => UserProfile.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<BookingInfo>> fetchBookings(
    UniRole role,
    Map<String, UserProfile> users,
  ) async {
    dynamic query = client.from('bookings').select('*, rooms(*)');
    if (role == UniRole.student) {
      query = query.eq('user_id', currentUserId);
    } else if (role == UniRole.teacher) {
      query = query.or(
        'user_id.eq.$currentUserId,teacher_id.eq.$currentUserId',
      );
    }
    final rows = await query
        .order('date', ascending: false)
        .order('start_time', ascending: false);
    return (rows as List)
        .map(
          (e) =>
              BookingInfo.fromMap(Map<String, dynamic>.from(e), users: users),
        )
        .toList();
  }

  Future<List<StudyGroupInfo>> fetchGroups(
    Map<String, UserProfile> users,
  ) async {
    final rows = await client
        .from('study_groups')
        .select('*, rooms(*)')
        .eq('status', 'active')
        .order('created_at', ascending: false);
    return (rows as List)
        .map(
          (e) => StudyGroupInfo.fromMap(
            Map<String, dynamic>.from(e),
            users: users,
          ),
        )
        .toList();
  }

  Future<List<GroupMemberInfo>> fetchGroupMembers(
    String groupId,
    Map<String, UserProfile> users,
  ) async {
    final rows = await client
        .from('group_members')
        .select()
        .eq('group_id', groupId)
        .order('joined_at');
    return (rows as List)
        .map(
          (e) => GroupMemberInfo.fromMap(
            Map<String, dynamic>.from(e),
            users: users,
          ),
        )
        .toList();
  }

  Future<List<GroupJoinRequestInfo>> fetchGroupJoinRequests(
    String groupId,
  ) async {
    final rows = await client
        .from('group_join_requests')
        .select()
        .eq('group_id', groupId)
        .order('requested_at', ascending: false);
    return (rows as List)
        .map((e) => GroupJoinRequestInfo.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<String> groupUserStatus(String groupId) async {
    final member = await client
        .from('group_members')
        .select('role')
        .eq('group_id', groupId)
        .eq('user_id', currentUserId)
        .maybeSingle();
    if (member != null)
      return member['role']?.toString() == 'admin' ? 'admin' : 'member';

    final pending = await client
        .from('group_join_requests')
        .select('id')
        .eq('group_id', groupId)
        .eq('student_id', currentUserId)
        .eq('status', 'pending')
        .maybeSingle();
    return pending == null ? 'none' : 'pending';
  }

  Future<List<AppNotification>> fetchNotifications() async {
    final rows = await client
        .from('notifications')
        .select()
        .eq('user_id', currentUserId)
        .order('created_at', ascending: false);
    return (rows as List)
        .map((e) => AppNotification.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<RoomRequestInfo>> fetchRequests(
    UniRole role,
    Map<String, UserProfile> users,
  ) async {
    dynamic query = client
        .from('room_requests')
        .select('*, rooms(*), bookings(*)');
    if (role == UniRole.teacher)
      query = query.eq('requested_by', currentUserId);
    final rows = await query.order('created_at', ascending: false);
    return (rows as List)
        .map(
          (e) => RoomRequestInfo.fromMap(
            Map<String, dynamic>.from(e),
            users: users,
          ),
        )
        .toList();
  }

  Future<List<SlotAvailability>> fetchSlotAvailability({
    required String roomId,
    required DateTime date,
  }) async {
    final rows = await client.rpc(
      'get_room_slot_availability',
      params: {'p_room_id': roomId, 'p_date': _isoDate(date)},
    );
    return (rows as List)
        .map((e) => SlotAvailability.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<BookingSlipInfo> fetchBookingSlip(String bookingId) async {
    final row = await client.rpc(
      'get_booking_slip',
      params: {'p_booking_id': bookingId},
    );
    return BookingSlipInfo.fromMap(Map<String, dynamic>.from(row as Map));
  }

  Future<BookingSlipInfo> bookSeat({
    required String roomId,
    required DateTime date,
    required String startTime,
    required String endTime,
    required String purpose,
  }) async {
    final bookingId = await client.rpc(
      'book_seat',
      params: {
        'p_room_id': roomId,
        'p_date': _isoDate(date),
        'p_start': startTime,
        'p_end': endTime,
        'p_purpose': purpose,
      },
    );
    return fetchBookingSlip(bookingId.toString());
  }

  Future<void> bookTeacherRoomSlot({
    required String roomId,
    required DateTime date,
    required String startTime,
    required String endTime,
    required String purpose,
  }) async {
    await client.rpc(
      'teacher_book_room_slot',
      params: {
        'p_room_id': roomId,
        'p_date': _isoDate(date),
        'p_start': startTime,
        'p_end': endTime,
        'p_purpose': purpose,
      },
    );
  }

  Future<void> cancelBooking(String bookingId) async {
    await client.rpc('cancel_booking', params: {'p_booking_id': bookingId});
  }

  Future<void> createGroup({
    required String name,
    required String description,
    required String? roomId,
    required DateTime date,
    required String startTime,
    required String endTime,
    required int maxMembers,
  }) async {
    await client.rpc(
      'create_study_group_with_admin',
      params: {
        'p_name': name,
        'p_description': description,
        'p_date': _isoDate(date),
        'p_start_time': startTime,
        'p_end_time': endTime,
        'p_max_members': maxMembers,
        'p_room_id': roomId,
      },
    );
  }

  Future<void> updateGroup({
    required String groupId,
    required String name,
    required String description,
    required String? roomId,
    required DateTime date,
    required String startTime,
    required String endTime,
    required int maxMembers,
  }) async {
    await client.rpc(
      'update_study_group_details',
      params: {
        'p_group_id': groupId,
        'p_name': name,
        'p_description': description,
        'p_date': _isoDate(date),
        'p_start_time': startTime,
        'p_end_time': endTime,
        'p_max_members': maxMembers,
        'p_room_id': roomId,
      },
    );
  }

  Future<void> deleteGroup(String groupId) async {
    await client.rpc(
      'cancel_study_group_by_admin',
      params: {'p_group_id': groupId},
    );
  }

  Future<void> requestToJoinGroup({
    required String groupId,
    required String name,
    required String contact,
    required String batch,
    required String department,
  }) async {
    await client.rpc(
      'request_to_join_group',
      params: {
        'p_group_id': groupId,
        'p_name': name,
        'p_contact_number': contact,
        'p_batch': batch,
        'p_department': department,
      },
    );
  }

  Future<void> approveGroupRequest(String requestId) async {
    await client.rpc(
      'approve_group_join_request',
      params: {'p_request_id': requestId},
    );
  }

  Future<void> rejectGroupRequest(String requestId) async {
    await client.rpc(
      'reject_group_join_request',
      params: {'p_request_id': requestId},
    );
  }

  Future<void> removeGroupMember({
    required String groupId,
    required String memberUserId,
  }) async {
    await client.rpc(
      'remove_group_member',
      params: {'p_group_id': groupId, 'p_member_id': memberUserId},
    );
  }

  /// Submit a single-week skip request for a weekly schedule occurrence.
  Future<void> submitSkipRequest({
    required String scheduleId,
    required DateTime skipDate,
    required String reason,
  }) async {
    await client.rpc(
      'teacher_cancel_request',
      params: {
        'p_schedule_id': scheduleId,
        'p_skip_date': _isoDate(skipDate),
        'p_reason': reason,
      },
    );
  }

  /// Admin permanently cancels a weekly recurring schedule.
  Future<void> cancelWeeklySchedule(String scheduleId) async {
    await client.rpc(
      'admin_cancel_weekly_schedule',
      params: {'p_schedule_id': scheduleId},
    );
  }

  /// Fetch all active weekly schedules (admin: all; teacher: own).
  Future<List<WeeklyScheduleInfo>> fetchWeeklySchedules() async {
    final rows = await client.rpc('fetch_teacher_weekly_schedules');
    return (rows as List)
        .map((e) => WeeklyScheduleInfo.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Fetch schedule exceptions (admin only). status: 'pending', 'approved', 'rejected'.
  Future<List<ScheduleExceptionInfo>> fetchScheduleExceptions(
    String? status,
  ) async {
    final rows = await client.rpc(
      'fetch_schedule_exceptions',
      params: <String, dynamic>{'p_status': status},
    );
    return (rows as List)
        .map((e) => ScheduleExceptionInfo.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> decideRequest(String requestId, bool approved) async {
    await client.rpc(
      'admin_decide_request',
      params: {'p_request_id': requestId, 'p_approved': approved},
    );
  }

  Future<String> addRoom({
    required String name,
    required String building,
    required int floor,
    required int totalSeats,
    required List<String> facilities,
  }) async {
    final row = await client
        .from('rooms')
        .insert({
          'name': name,
          'building': building,
          'floor': floor,
          'total_seats': totalSeats,
          'available_seats': totalSeats,
          'facilities': facilities,
          'status': 'available',
          'rating': 0,
        })
        .select('id')
        .single();
    return row['id'].toString();
  }

  Future<void> assignTeacherRoom({
    required String roomId,
    required String teacherId,
    required DateTime date,
    required List<String> slots,
  }) async {
    if (slots.isEmpty) throw Exception('Select at least one time slot.');
    await client.rpc(
      'admin_assign_teacher_room',
      params: {
        'p_room_id': roomId,
        'p_teacher_id': teacherId,
        'p_date': _isoDate(date),
        'p_slots': slots,
      },
    );
  }

  Future<void> updateRoom(
    RoomInfo room, {
    String? name,
    String? building,
    int? floor,
    int? totalSeats,
    List<String>? facilities,
    String? status,
  }) async {
    final newTotal = totalSeats ?? room.capacity;
    final delta = newTotal - room.capacity;
    final newAvailable = math.max(0, room.available + delta);
    await client
        .from('rooms')
        .update({
          if (name != null) 'name': name,
          if (building != null) 'building': building,
          if (floor != null) 'floor': floor,
          if (totalSeats != null) 'total_seats': totalSeats,
          if (totalSeats != null) 'available_seats': newAvailable,
          if (facilities != null) 'facilities': facilities,
          if (status != null) 'status': status,
        })
        .eq('id', room.id);
  }

  Future<void> deleteRoom(String roomId) async {
    // Step 1: Delete room_requests (references both rooms AND bookings — no CASCADE)
    try {
      await client.from('room_requests').delete().eq('room_id', roomId);
    } catch (_) {}

    // Step 2: Delete bookings (has CASCADE but also have booking_slips as children)
    // First delete booking_slips that reference these bookings
    try {
      final bookingIds = await client
          .from('bookings')
          .select('id')
          .eq('room_id', roomId);
      for (final b in bookingIds) {
        try {
          await client.from('booking_slips').delete().eq('booking_id', b['id']);
        } catch (_) {}
      }
    } catch (_) {}
    try {
      await client.from('bookings').delete().eq('room_id', roomId);
    } catch (_) {}

    // Step 3: Nullify study_groups.room_id (no CASCADE — set to null to unlink)
    try {
      await client
          .from('study_groups')
          .update({'room_id': null})
          .eq('room_id', roomId);
    } catch (_) {}

    // Step 4: Delete the room (room_ratings CASCADE auto-deletes)
    await client.from('rooms').delete().eq('id', roomId);
  }

  Future<void> updateUserRoleStatus(
    String userId,
    UniRole role,
    String status,
  ) async {
    await client
        .from('profiles')
        .update({'role': role.value, 'status': status})
        .eq('id', userId);
  }

  Future<void> deleteUser(String userId) async {
    await client.rpc(
      'admin_delete_user_activity',
      params: {'p_user_id': userId},
    );
  }

  Future<void> markNotificationRead(String id) async {
    await client.from('notifications').update({'is_read': true}).eq('id', id);
  }

  Future<List<EventInfo>> fetchEvents() async {
    final rows = await client
        .from('events')
        .select()
        .order('date', ascending: true);
    return (rows as List)
        .map((e) => EventInfo.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> addEvent({
    required String name,
    required String description,
    required DateTime date,
    required String place,
    required String duration,
    required String guests,
  }) async {
    await client.from('events').insert({
      'name': name,
      'description': description,
      'date': _isoDate(date),
      'place': place,
      'duration': duration,
      'guests': guests,
    });
  }

  Future<void> updateEvent({
    required String id,
    required String name,
    required String description,
    required DateTime date,
    required String place,
    required String duration,
    required String guests,
  }) async {
    await client
        .from('events')
        .update({
          'name': name,
          'description': description,
          'date': _isoDate(date),
          'place': place,
          'duration': duration,
          'guests': guests,
        })
        .eq('id', id);
  }

  Future<void> deleteEvent(String id) async {
    await client.from('events').delete().eq('id', id);
  }
}
