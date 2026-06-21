part of 'package:unispace/app/unispace_runtime.dart';

class NavEntry {
  final String id;
  final String icon;
  final IconData? iconData;
  final IconData? inactiveIconData;
  final String label;
  final String? badge;
  final Color? badgeColor;
  const NavEntry(
    this.id,
    this.icon,
    this.label, {
    this.iconData,
    this.inactiveIconData,
    this.badge,
    this.badgeColor,
  });
}

const Map<String, String> fixedTeacherSlots = {
  '08:00|09:00': '08:00 AM – 09:00 AM',
  '09:00|10:00': '09:00 AM – 10:00 AM',
  '10:00|11:00': '10:00 AM – 11:00 AM',
  '11:00|12:00': '11:00 AM – 12:00 PM',
  '12:00|13:00': '12:00 PM – 01:00 PM',
  '13:00|14:00': '01:00 PM – 02:00 PM',
  '14:00|15:00': '02:00 PM – 03:00 PM',
  '15:00|16:00': '03:00 PM – 04:00 PM',
};

class RoomInfo {
  final String id;
  final String name;
  final String icon;
  final String location;
  final String building;
  final int floor;
  final int capacity;
  final int available;
  final double rating;
  final List<String> tags;
  final List<Color> colors;
  final String status;

  const RoomInfo({
    required this.id,
    required this.name,
    required this.icon,
    required this.location,
    required this.building,
    required this.floor,
    required this.capacity,
    required this.available,
    required this.rating,
    required this.tags,
    required this.colors,
    required this.status,
  });

  factory RoomInfo.fromMap(Map<String, dynamic> row) {
    final building = row['building']?.toString() ?? 'Campus';
    final floor = _asInt(row['floor'], 1);
    final name = row['name']?.toString() ?? 'Study Room';
    final tags = _asStringList(row['facilities']);
    final status = row['status']?.toString() ?? 'available';
    return RoomInfo(
      id: row['id']?.toString() ?? '',
      name: name,
      icon: _iconForRoom(name, tags),
      building: building,
      floor: floor,
      location: '$building, Floor $floor',
      capacity: _asInt(row['total_seats'], 0),
      available: _asInt(row['available_seats'], 0),
      rating: _asDouble(row['rating'], 0),
      tags: tags.map((e) => _tagLabel(e)).toList(),
      colors: _colorsForRoom(name),
      status: status,
    );
  }

  bool get isFull => available <= 0 || status == 'fully_booked';
  bool get isPending => status == 'pending_approval' || status == 'unavailable';
  double get availablePercent =>
      capacity == 0 ? 0 : (available / capacity).clamp(0, 1).toDouble();
  String get displayStatus => isFull
      ? 'Full'
      : isPending
      ? 'Pending'
      : available < (capacity * .35)
      ? 'Busy'
      : 'Available';
}

class SlotAvailability {
  final String slotKey;
  final String timeSlot;
  final int totalSeats;
  final int bookedSeats;
  final int availableSeats;
  final String status;
  final String? teacherName;
  final String? teacherEmail;
  final String? teacherBookingId;

  const SlotAvailability({
    required this.slotKey,
    required this.timeSlot,
    required this.totalSeats,
    required this.bookedSeats,
    required this.availableSeats,
    required this.status,
    this.teacherName,
    this.teacherEmail,
    this.teacherBookingId,
  });

  factory SlotAvailability.fromMap(Map<String, dynamic> row) =>
      SlotAvailability(
        slotKey: row['slot_key']?.toString() ?? '',
        timeSlot: row['time_slot']?.toString() ?? '',
        totalSeats: _asInt(row['total_seats']),
        bookedSeats: _asInt(row['booked_seats']),
        availableSeats: _asInt(row['available_seats']),
        status:
            row['slot_status']?.toString() ??
            row['status']?.toString() ??
            'available',
        teacherName: row['teacher_name']?.toString(),
        teacherEmail: row['teacher_email']?.toString(),
        teacherBookingId: row['teacher_booking_id']?.toString(),
      );

  bool get isBlockedByAdmin =>
      status == 'blocked_by_admin' ||
      status == 'teacher_assigned' ||
      status == 'cancellation_pending';
  bool get isFullyBooked => status == 'fully_booked' || availableSeats <= 0;
  bool get studentSelectable =>
      !isBlockedByAdmin &&
      !isFullyBooked &&
      (status == 'available' || status == 'partially_booked');
  bool get teacherSelectable =>
      !isBlockedByAdmin &&
      (status == 'available' ||
          status == 'partially_booked' ||
          status == 'fully_booked');
  bool get adminSelectable => status == 'available';

  Color get statusColor {
    if (isBlockedByAdmin) return AppPalette.danger;
    if (status == 'cancellation_pending') return AppPalette.warn;
    if (isFullyBooked) return AppPalette.text3;
    if (status == 'partially_booked') return AppPalette.warn;
    return AppPalette.accent3;
  }

  String get statusLabel {
    switch (status) {
      case 'available':
        return 'Available';
      case 'partially_booked':
        return 'Partially Booked';
      case 'fully_booked':
        return 'Fully Booked';
      case 'blocked_by_admin':
      case 'teacher_assigned':
        return teacherName == null || teacherName!.trim().isEmpty
            ? 'Blocked by Teacher'
            : 'Blocked: $teacherName';
      case 'cancellation_pending':
        return teacherName == null || teacherName!.trim().isEmpty
            ? 'Teacher Cancellation Pending'
            : 'Pending: $teacherName';
      default:
        return status.replaceAll('_', ' ');
    }
  }
}

class BookingSlipInfo {
  final String bookingId;
  final String slipNumber;
  final String studentName;
  final String studentEmail;
  final String roomName;
  final String roomLocation;
  final String date;
  final String timeSlot;
  final String seatNumber;
  final String status;
  final String createdAt;

  const BookingSlipInfo({
    required this.bookingId,
    required this.slipNumber,
    required this.studentName,
    required this.studentEmail,
    required this.roomName,
    required this.roomLocation,
    required this.date,
    required this.timeSlot,
    required this.seatNumber,
    required this.status,
    required this.createdAt,
  });

  factory BookingSlipInfo.fromMap(Map<String, dynamic> row) {
    final id = row['booking_id']?.toString() ?? '';
    final fallbackSlip =
        'BK-${id.substring(0, math.min(8, id.length)).toUpperCase()}';
    return BookingSlipInfo(
      bookingId: id,
      slipNumber: row['slip_number']?.toString() ?? fallbackSlip,
      studentName: row['student_name']?.toString() ?? 'Student',
      studentEmail: row['student_email']?.toString() ?? '',
      roomName: row['room_name']?.toString() ?? 'Study Room',
      roomLocation: row['room_location']?.toString() ?? 'Campus',
      date: row['booking_date']?.toString() ?? '',
      timeSlot: row['time_slot']?.toString() ?? '',
      seatNumber: row['seat_number']?.toString() ?? '-',
      status: row['status']?.toString() ?? 'confirmed',
      createdAt: row['created_at']?.toString() ?? '',
    );
  }
}

class BookingInfo {
  final String id;
  final String roomId;
  final String roomName;
  final String roomLocation;
  final String roomBuilding;
  final List<String> facilities;
  final String userId;
  final String userName;
  final String teacherId;
  final String? bookedByAdminId;
  final String bookingType;
  final String date;
  final String startTime;
  final String endTime;
  final String timeSlot;
  final String status;
  final String purpose;
  final int seatsBooked;

  const BookingInfo({
    required this.id,
    required this.roomId,
    required this.roomName,
    required this.roomLocation,
    required this.roomBuilding,
    required this.facilities,
    required this.userId,
    required this.userName,
    required this.teacherId,
    required this.bookedByAdminId,
    required this.bookingType,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.timeSlot,
    required this.status,
    required this.purpose,
    required this.seatsBooked,
  });

  factory BookingInfo.fromMap(
    Map<String, dynamic> row, {
    Map<String, UserProfile> users = const {},
  }) {
    final room = row['rooms'] is Map
        ? Map<String, dynamic>.from(row['rooms'])
        : <String, dynamic>{};
    final bookingType =
        row['booking_type']?.toString() ?? 'student_seat_booking';
    final userId = row['user_id']?.toString() ?? '';
    final teacherId =
        row['teacher_id']?.toString() ??
        (bookingType == 'teacher_room_booking' ? userId : '');
    final profileId = teacherId.isNotEmpty ? teacherId : userId;
    final profile = users[profileId] ?? users[userId];
    final building = room['building']?.toString() ?? 'Campus';
    final floor = _asInt(room['floor'], 1);
    final start = _shortTime(row['start_time']?.toString() ?? '');
    final end = _shortTime(row['end_time']?.toString() ?? '');
    return BookingInfo(
      id: row['id']?.toString() ?? '',
      roomId: row['room_id']?.toString() ?? room['id']?.toString() ?? '',
      roomName:
          room['name']?.toString() ??
          row['room_name']?.toString() ??
          'Study Room',
      roomLocation: '$building, Floor $floor',
      roomBuilding: building,
      facilities: _asStringList(
        room['facilities'],
      ).map((e) => _tagLabel(e)).toList(),
      userId: profileId,
      userName:
          profile?.fullName ??
          row['user_name']?.toString() ??
          (bookingType == 'teacher_room_booking' ? 'Teacher' : 'User'),
      teacherId: teacherId,
      bookedByAdminId: row['booked_by_admin_id']?.toString(),
      bookingType: bookingType,
      date: row['date']?.toString() ?? '',
      startTime: start,
      endTime: end,
      timeSlot: (row['time_slot']?.toString().trim().isNotEmpty ?? false)
          ? row['time_slot'].toString()
          : '$start – $end',
      status:
          row['status']?.toString() ??
          (bookingType == 'teacher_room_booking' ? 'active' : 'confirmed'),
      purpose:
          row['purpose']?.toString() ??
          (bookingType == 'teacher_room_booking'
              ? 'Admin-assigned room booking'
              : 'Study'),
      seatsBooked: _asInt(row['seats_booked'], 1),
    );
  }

  bool get isTeacherRoomBooking => bookingType == 'teacher_room_booking';
  bool get canRequestTeacherCancellation =>
      isTeacherRoomBooking &&
      (status == 'active' || status == 'confirmed' || status == 'pending');
  String get displayDate => _dateDisplay(date);
  String get timeRange =>
      timeSlot.trim().isNotEmpty ? timeSlot : '$startTime – $endTime';
  String get facilitiesText =>
      facilities.isEmpty ? 'No facilities listed' : facilities.join(' • ');
}

class WeeklyScheduleInfo {
  final String id;
  final String roomId;
  final String roomName;
  final String roomLocation;
  final String teacherId;
  final String teacherName;
  final String teacherEmail;
  final int dayOfWeek; // 0=Sun … 6=Sat
  final String dayName; // 'Sunday' … 'Saturday'
  final String startTime;
  final String endTime;
  final String timeSlot;
  final String status; // 'active', 'cancelled'
  final DateTime nextDate; // Next upcoming date matching dayOfWeek
  final String? assignedBy;
  final DateTime createdAt;

  const WeeklyScheduleInfo({
    required this.id,
    required this.roomId,
    required this.roomName,
    required this.roomLocation,
    required this.teacherId,
    required this.teacherName,
    required this.teacherEmail,
    required this.dayOfWeek,
    required this.dayName,
    required this.startTime,
    required this.endTime,
    required this.timeSlot,
    required this.status,
    required this.nextDate,
    this.assignedBy,
    required this.createdAt,
  });

  factory WeeklyScheduleInfo.fromMap(Map<String, dynamic> row) {
    final nextDateRaw = row['next_date']?.toString() ?? '';
    final nextDate =
        DateTime.tryParse(nextDateRaw) ??
        _nextDateForDow(_asInt(row['day_of_week'], 0));
    return WeeklyScheduleInfo(
      id: row['id']?.toString() ?? '',
      roomId: row['room_id']?.toString() ?? '',
      roomName: row['room_name']?.toString() ?? 'Room',
      roomLocation: row['room_location']?.toString() ?? '',
      teacherId: row['teacher_id']?.toString() ?? '',
      teacherName: row['teacher_name']?.toString() ?? 'Teacher',
      teacherEmail: row['teacher_email']?.toString() ?? '',
      dayOfWeek: _asInt(row['day_of_week'], 0),
      dayName:
          row['day_name']?.toString() ??
          _dowName(_asInt(row['day_of_week'], 0)),
      startTime: _shortTime(row['start_time']?.toString() ?? ''),
      endTime: _shortTime(row['end_time']?.toString() ?? ''),
      timeSlot: row['time_slot']?.toString() ?? '',
      status: row['status']?.toString() ?? 'active',
      nextDate: nextDate,
      assignedBy: row['assigned_by']?.toString(),
      createdAt:
          DateTime.tryParse(row['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  String get nextDateDisplay => _dateDisplay(_isoDate(nextDate));
  String get fullDayLabel => 'Every $dayName';
  String get displayInfo => '$fullDayLabel • $timeSlot';
}

class _TeacherNextClassSlot {
  final String roomName;
  final String roomLocation;
  final DateTime occurrenceDate;
  final DateTime startDateTime;
  final String scheduleLabel;
  final String timeSlot;
  final String status;
  final String sourceLabel;
  final WeeklyScheduleInfo? weeklySchedule;

  const _TeacherNextClassSlot({
    required this.roomName,
    required this.roomLocation,
    required this.occurrenceDate,
    required this.startDateTime,
    required this.scheduleLabel,
    required this.timeSlot,
    required this.status,
    required this.sourceLabel,
    this.weeklySchedule,
  });
}

class _TeacherAssignedRoomItem {
  final WeeklyScheduleInfo? schedule;
  final BookingInfo? booking;

  const _TeacherAssignedRoomItem.schedule(this.schedule) : booking = null;
  const _TeacherAssignedRoomItem.booking(this.booking) : schedule = null;

  bool get isDirectBooking => booking != null;
}

class ScheduleExceptionInfo {
  final String id;
  final String scheduleId;
  final String roomName;
  final String teacherName;
  final String dayName;
  final String timeSlot;
  final String skipDate;
  final String reason;
  final String requestedBy;
  final String status;
  final DateTime createdAt;

  const ScheduleExceptionInfo({
    required this.id,
    required this.scheduleId,
    required this.roomName,
    required this.teacherName,
    required this.dayName,
    required this.timeSlot,
    required this.skipDate,
    required this.reason,
    required this.requestedBy,
    required this.status,
    required this.createdAt,
  });

  factory ScheduleExceptionInfo.fromMap(Map<String, dynamic> row) {
    return ScheduleExceptionInfo(
      id: row['id']?.toString() ?? '',
      scheduleId: row['schedule_id']?.toString() ?? '',
      roomName: row['room_name']?.toString() ?? 'Room',
      teacherName: row['teacher_name']?.toString() ?? 'Teacher',
      dayName: row['day_name']?.toString() ?? '',
      timeSlot: row['time_slot']?.toString() ?? '',
      skipDate: row['skip_date']?.toString() ?? '',
      reason: row['reason']?.toString() ?? '',
      requestedBy: row['requested_by']?.toString() ?? '',
      status: row['status']?.toString() ?? 'pending',
      createdAt:
          DateTime.tryParse(row['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  String get skipDateDisplay => _dateDisplay(skipDate);
}

class _AdminActivityItem {
  final String title;
  final String subtitle;
  final String status;
  final String initials;
  final DateTime timestamp;

  const _AdminActivityItem({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.initials,
    required this.timestamp,
  });
}

String _dowName(int dow) {
  const names = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];
  return (dow >= 0 && dow < 7) ? names[dow] : 'Day';
}

DateTime _nextDateForDow(int dow) {
  final today = DateTime.now();
  int todayDow = today.weekday % 7; // Dart: Mon=1…Sun=7, convert to 0=Sun
  int daysAhead = (dow - todayDow + 7) % 7;
  if (daysAhead == 0) daysAhead = 7;
  return today.add(Duration(days: daysAhead));
}

class EventInfo {
  final String id;
  final String name;
  final String description;
  final String date;
  final String place;
  final String duration;
  final String guests;
  final DateTime createdAt;

  EventInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.date,
    required this.place,
    required this.duration,
    required this.guests,
    required this.createdAt,
  });

  factory EventInfo.fromMap(Map<String, dynamic> map) {
    return EventInfo(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      date: map['date']?.toString() ?? '',
      place: map['place']?.toString() ?? '',
      duration: map['duration']?.toString() ?? '',
      guests: map['guests']?.toString() ?? '',
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'].toString())
          : DateTime.now(),
    );
  }

  String get displayDate => _dateDisplay(date);
}

class StudyGroupInfo {
  final String id;
  final String name;
  final String description;
  final String? roomId;
  final String roomName;
  final String adminName;
  final String createdBy;
  final String date;
  final String startTime;
  final String endTime;
  final String timeSlot;
  final String status;
  final int memberCount;
  final int maxMembers;

  const StudyGroupInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.roomId,
    required this.roomName,
    required this.adminName,
    required this.createdBy,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.timeSlot,
    required this.status,
    required this.memberCount,
    required this.maxMembers,
  });

  factory StudyGroupInfo.fromMap(
    Map<String, dynamic> row, {
    Map<String, UserProfile> users = const {},
  }) {
    final room = row['rooms'] is Map
        ? Map<String, dynamic>.from(row['rooms'])
        : <String, dynamic>{};
    final createdBy = row['created_by']?.toString() ?? '';
    final start = row['start_time']?.toString() ?? '';
    final end = row['end_time']?.toString() ?? '';
    return StudyGroupInfo(
      id: row['id']?.toString() ?? '',
      name: row['name']?.toString() ?? 'Study Group',
      description: row['description']?.toString() ?? 'Group Study Session',
      roomId: row['room_id']?.toString(),
      roomName: room['name']?.toString() ?? 'No room selected',
      adminName: users[createdBy]?.fullName ?? 'Group Admin',
      createdBy: createdBy,
      date: row['date']?.toString() ?? '',
      startTime: _shortTime(start),
      endTime: _shortTime(end),
      timeSlot: (row['time_slot']?.toString().trim().isNotEmpty ?? false)
          ? row['time_slot'].toString()
          : '${_shortTime(start)} – ${_shortTime(end)}',
      status: row['status']?.toString() ?? 'active',
      memberCount: _asInt(row['member_count'], 0),
      maxMembers: _asInt(row['max_members'], 10),
    );
  }

  bool get isFull => memberCount >= maxMembers;
  String get displayDate => date.isEmpty ? 'No date' : _dateDisplay(date);
}

class GroupMemberInfo {
  final String id;
  final String groupId;
  final String userId;
  final String role;
  final String name;
  final String contact;
  final String batch;
  final String department;

  const GroupMemberInfo({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.role,
    required this.name,
    required this.contact,
    required this.batch,
    required this.department,
  });

  factory GroupMemberInfo.fromMap(
    Map<String, dynamic> row, {
    Map<String, UserProfile> users = const {},
  }) {
    final userId = row['user_id']?.toString() ?? '';
    return GroupMemberInfo(
      id: row['id']?.toString() ?? '',
      groupId: row['group_id']?.toString() ?? '',
      userId: userId,
      role: row['role']?.toString() ?? 'member',
      name: _firstNonEmpty([row['name'], users[userId]?.fullName, 'Student']),
      contact: _firstNonEmpty([row['contact_number'], 'Not provided']),
      batch: _firstNonEmpty([row['batch'], 'Not provided']),
      department: _firstNonEmpty([row['department'], 'Not provided']),
    );
  }

  bool get isAdmin => role == 'admin';
}

class GroupJoinRequestInfo {
  final String id;
  final String groupId;
  final String studentId;
  final String name;
  final String contact;
  final String batch;
  final String department;
  final String status;
  final DateTime requestedAt;

  const GroupJoinRequestInfo({
    required this.id,
    required this.groupId,
    required this.studentId,
    required this.name,
    required this.contact,
    required this.batch,
    required this.department,
    required this.status,
    required this.requestedAt,
  });

  factory GroupJoinRequestInfo.fromMap(Map<String, dynamic> row) =>
      GroupJoinRequestInfo(
        id: row['id']?.toString() ?? '',
        groupId: row['group_id']?.toString() ?? '',
        studentId: row['student_id']?.toString() ?? '',
        name: row['name']?.toString() ?? 'Student',
        contact: row['contact_number']?.toString() ?? 'Not provided',
        batch: row['batch']?.toString() ?? 'Not provided',
        department: row['department']?.toString() ?? 'Not provided',
        status: row['status']?.toString() ?? 'pending',
        requestedAt:
            DateTime.tryParse(row['requested_at']?.toString() ?? '') ??
            DateTime.now(),
      );
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromMap(Map<String, dynamic> row) => AppNotification(
    id: row['id']?.toString() ?? '',
    title: row['title']?.toString() ?? 'Notification',
    body: row['body']?.toString() ?? '',
    type: row['type']?.toString() ?? 'system',
    isRead: row['is_read'] == true,
    createdAt:
        DateTime.tryParse(row['created_at']?.toString() ?? '') ??
        DateTime.now(),
  );
}

class UserProfile {
  final String id;
  final String fullName;
  final String email;
  final UniRole role;
  final String status;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.status,
  });

  factory UserProfile.fromMap(Map<String, dynamic> row) => UserProfile(
    id: row['id']?.toString() ?? '',
    fullName: row['full_name']?.toString() ?? 'User',
    email: row['email']?.toString() ?? '',
    role: detectRoleFromName(row['role']?.toString()) ?? UniRole.student,
    status: row['status']?.toString() ?? 'active',
  );

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return role.initials;
    if (parts.length == 1)
      return parts.first
          .substring(0, math.min(2, parts.first.length))
          .toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class RoomRequestInfo {
  final String id;
  final String roomId;
  final String roomName;
  final String requestedBy;
  final String requesterName;
  final String reason;
  final String status;
  final String createdAt;
  final String? bookingId;
  final String bookingDate;
  final String timeSlot;

  const RoomRequestInfo({
    required this.id,
    required this.roomId,
    required this.roomName,
    required this.requestedBy,
    required this.requesterName,
    required this.reason,
    required this.status,
    required this.createdAt,
    this.bookingId,
    required this.bookingDate,
    required this.timeSlot,
  });

  factory RoomRequestInfo.fromMap(
    Map<String, dynamic> row, {
    Map<String, UserProfile> users = const {},
  }) {
    final room = row['rooms'] is Map
        ? Map<String, dynamic>.from(row['rooms'])
        : <String, dynamic>{};
    final booking = row['bookings'] is Map
        ? Map<String, dynamic>.from(row['bookings'])
        : <String, dynamic>{};
    final requestedBy =
        row['requested_by']?.toString() ?? row['teacher_id']?.toString() ?? '';
    final start = _shortTime(booking['start_time']?.toString() ?? '');
    final end = _shortTime(booking['end_time']?.toString() ?? '');
    return RoomRequestInfo(
      id: row['id']?.toString() ?? '',
      roomId: row['room_id']?.toString() ?? '',
      roomName: room['name']?.toString() ?? 'Study Room',
      requestedBy: requestedBy,
      requesterName: users[requestedBy]?.fullName ?? 'Teacher',
      reason: row['reason']?.toString() ?? 'Cancellation requested',
      status: row['status']?.toString() ?? 'pending',
      createdAt: _dateDisplay(row['created_at']?.toString() ?? ''),
      bookingId: row['booking_id']?.toString(),
      bookingDate: _dateDisplay(booking['date']?.toString() ?? ''),
      timeSlot: (booking['time_slot']?.toString().trim().isNotEmpty ?? false)
          ? booking['time_slot'].toString()
          : '$start – $end',
    );
  }
}
