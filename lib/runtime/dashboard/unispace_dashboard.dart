part of 'package:unispace/app/unispace_runtime.dart';

class UniSpaceDashboard extends StatefulWidget {
  final AuthSession user;
  final VoidCallback onSignOut;
  const UniSpaceDashboard({
    super.key,
    required this.user,
    required this.onSignOut,
  });

  @override
  State<UniSpaceDashboard> createState() => _UniSpaceDashboardState();
}

/// Shared mutable dashboard state. Each role-focused section below uses this
/// base so the original private fields remain private and behavior-compatible.
abstract class _DashboardStateBase extends State<UniSpaceDashboard> {
  late final UniSpaceRepository _repo;
  late final UniRole _role;
  late String _page;
  RealtimeChannel? _channel;
  Timer? _toastTimer;
  String? _toastMessage;
  bool _toastVisible = false;
  bool _loading = true;
  String? _error;
  String _activeRoomFilter = 'All Rooms';
  String _activeBookingFilter = 'All';
  String _adminTeacherFilter = 'all';
  String _adminRoomFilter = 'all';
  String _adminSlotFilter = 'all';
  String _adminBuildingFilter = 'all';
  String _adminManagedRoomFilter = 'all';
  String _adminManagedBuildingFilter = 'all';
  DateTime? _adminDateFilter;

  // Teacher filter variables
  DateTime? _teacherDateFilter;
  String _teacherBuildingFilter = 'All';
  String _teacherStatusFilter = 'All';

  List<RoomInfo> _rooms = [];
  List<BookingInfo> _bookings = [];
  List<StudyGroupInfo> _groups = [];
  List<AppNotification> _notifications = [];
  List<UserProfile> _users = [];
  List<RoomRequestInfo> _requests = [];
  List<SlotAvailability> _todaySlots = [];
  Map<String, List<SlotAvailability>> _todaySlotsByRoom = {};
  List<EventInfo> _events = [];
  List<WeeklyScheduleInfo> _weeklySchedules = [];
  List<ScheduleExceptionInfo> _scheduleExceptions = [];
  String _adminDayFilter = 'all';

  Map<String, UserProfile> get _userMap => {for (final u in _users) u.id: u};
  int get _unreadCount => _notifications.where((n) => !n.isRead).length;
  List<RoomRequestInfo> get _pendingRequests =>
      _requests.where((r) => r.status == 'pending').toList();
  List<ScheduleExceptionInfo> get _pendingExceptions =>
      _scheduleExceptions.where((e) => e.status == 'pending').toList();
  List<BookingInfo> get _activeBookings => _bookings
      .where(
        (b) => [
          'confirmed',
          'pending',
          'active',
          'cancellation_pending',
        ].contains(b.status),
      )
      .toList();
  List<UserProfile> get _teachers => _users
      .where((u) => u.role == UniRole.teacher && u.status == 'active')
      .toList();

  // Getter implemented by the dashboard core section.
  List<String> get _buildingFilterOptions;

  // Cross-section member contract. Implementations live in focused sections.
  RoomInfo? _roomById(String roomId);

  bool _matchesBuildingFilter(String building, String filter);

  DateTime _dateOnly(DateTime value);

  TimeOfDay? _parseScheduleTime(String value);

  DateTime _scheduleDateTime(
    DateTime date,
    String time, {
    TimeOfDay? fallback,
    int fallbackHourOffset = 0,
  });

  DateTime _scheduleOccurrenceEnd(WeeklyScheduleInfo schedule, DateTime date);

  DateTime _nextOccurrenceForSchedule(
    WeeklyScheduleInfo schedule, {
    DateTime? from,
  });

  ScheduleExceptionInfo? _scheduleExceptionForDate(
    WeeklyScheduleInfo schedule,
    DateTime date,
    String status,
  );

  bool _scheduleExceptionStillApplies(
    WeeklyScheduleInfo schedule,
    ScheduleExceptionInfo exception, {
    DateTime? now,
  });

  ScheduleExceptionInfo? _activeApprovedSkipException(
    WeeklyScheduleInfo schedule, {
    DateTime? now,
  });

  DateTime _nextActiveOccurrenceForSchedule(WeeklyScheduleInfo schedule);

  DateTime _statusDateForSchedule(
    WeeklyScheduleInfo schedule, {
    bool useTeacherDateFilter = true,
  });

  String _displayStatusForSchedule(
    WeeklyScheduleInfo schedule, {
    DateTime? occurrenceDate,
  });

  void _subscribeRealtime();

  Future<void> _loadAll({bool silent = false});

  void _navigate(String page);

  void _showToast(String message);

  Future<void> _runAction(
    Future<void> Function() action,
    String success,
  );

  Widget build(BuildContext context);

  Widget _toastOverlay();

  List<NavEntry> _navItems(UniRole role);

  Widget _bottomNavFooter({required bool isDesktop});

  Widget _bottomNavTile(NavEntry item, {required bool isDesktop});

  Widget _topBar({required bool isDesktop});

  Widget _logoHeader();

  Widget _profileMenuButton();

  Widget _searchBar();

  Widget _loadingView();

  Widget _pageBody();

  Widget _errorPanel();

  Widget _studentHomeGreetingHeader();

  Widget _studentUpcomingBookingCard();

  Widget _studentLiveOccupancyCard();

  Widget _studentQuickActionsGrid();

  Widget _studentPopularRoomCard(RoomInfo room);

  Widget _studentPopularRoomsGrid();

  Widget _studentHome();

  Widget _studentHomeEventsCard(List<EventInfo> events);

  Widget _studentHomeHorizontalEventCard(EventInfo event);

  Widget _roomsPage();

  List<RoomInfo> _filterRooms(List<RoomInfo> rooms);

  Widget _myBookingsPage();

  List<BookingInfo> _filteredBookings(List<BookingInfo> bookings);

  bool _bookingIsCancelled(BookingInfo booking);

  bool _bookingIsCompleted(BookingInfo booking);

  bool _bookingIsUpcoming(BookingInfo booking);

  String _bookingCurrentStatus(BookingInfo booking);

  DateTime? _bookingDateTime(BookingInfo booking, String timeText);

  bool _slotHasEnded(DateTime date, SlotAvailability slot);

  Widget _groupsPage();

  Widget _notificationsPage();

  Widget _profilePage();

  String _profileValue(String? value);

  Widget _profileDetailRow(IconData icon, String label, String value);

  bool _isExcludedNextClassStatus(String status);

  _TeacherNextClassSlot? _nextTeacherRoomSlot();

  Widget _teacherDashboard();

  Widget _dashboardStatBadge(String text);

  Widget _teacherNextClassCard(_TeacherNextClassSlot slot);

  Widget _nextClassInfoItem(IconData icon, String text);

  Widget _teacherDashboardEventsCard(List<EventInfo> events);

  List<_TeacherAssignedRoomItem> _filteredTeacherAssignedRoomItems();

  bool _matchesTeacherAssignedBuildingFilter(_TeacherAssignedRoomItem item);

  bool _matchesTeacherAssignedDateFilter(_TeacherAssignedRoomItem item);

  bool _matchesTeacherAssignedStatusFilter(_TeacherAssignedRoomItem item);

  Widget _teacherAssignedRoomsPage();

  Widget _teacherAssignedScheduleCard(WeeklyScheduleInfo schedule);

  Widget _teacherAssignedBookingCard(BookingInfo booking);

  Widget _teacherEventsPage();

  Widget _teacherEventCard(EventInfo event);

  Widget _studentEventsPage();

  Widget _studentEventCard(EventInfo event);

  Widget _teacherBookings();

  Widget _teacherCancelRequests();

  Widget _weeklyScheduleTable(
    List<WeeklyScheduleInfo> schedules, {
    required bool teacherActions,
  });

  Widget _exceptionCancelItem(ScheduleExceptionInfo exception);

  Future<void> _showTeacherSkipDialog(WeeklyScheduleInfo schedule);

  Widget _adminDashboard();

  Widget _adminStatCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    required String sub,
    required Color subColor,
    bool highlight = false,
  });

  Widget _quickActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    String? badge,
  });

  List<_AdminActivityItem> _adminActivityItems();

  Color _activityStatusColor(String status);

  Widget _adminRecentActivity();

  Widget _legacyAdminRecentActivity();

  Widget _adminUsers();

  List<RoomInfo> _filteredAdminRooms();

  Widget _adminRoomManagementFilters();

  Widget _adminRooms();

  Widget _adminEventsPage();

  Widget _adminEventCard(EventInfo event);

  Widget _eventDetailRow(IconData icon, String text);

  Future<void> _showEventDialog({EventInfo? event});

  Widget _adminMonitor();

  Widget _monitorChip(String label, int count, Color color);

  Widget _adminBookingCards(List<WeeklyScheduleInfo> schedules);

  Widget _bookingDetailItem(IconData icon, String text);

  Widget _bookingDetailDivider();

  Widget _bookingTable(
    List<BookingInfo> bookings, {
    bool studentActions = false,
    bool teacherActions = false,
    bool adminActions = false,
  });

  List<WeeklyScheduleInfo> _filteredAdminTeacherSchedules();

  Widget _adminBookingFilters();

  Widget _filterField({
    required String label,
    required Widget child,
    required double width,
  });

  Widget _userTable();

  Future<void> _openBooking(RoomInfo room);

  Future<void> _showBookingSlip(BookingSlipInfo slip);

  Widget _slipRow(String label, String value);

  Future<void> _showCreateGroupDialog();

  Future<void> _showEditGroupDialog(StudyGroupInfo group);

  Future<void> _confirmDeleteGroup(StudyGroupInfo group);

  Widget _slotChoiceWrap({
    required List<SlotAvailability> availability,
    required String selectedSlot,
    required ValueChanged<String> onSelect,
    bool showUnchecked = false,
  });

  Future<void> _showJoinGroupDialog();

  Future<void> _showJoinRequestDialog(StudyGroupInfo group);

  Future<void> _showMembersSheet(StudyGroupInfo group);

  Future<void> _showJoinRequestsSheet(StudyGroupInfo group);

  Future<void> _showRoomDialog({RoomInfo? room});

  Future<void> _showUserDialog(UserProfile user);

  Future<void> _confirmDeleteUser(UserProfile user);

  Widget _roomGrid(List<RoomInfo> rooms, {bool adminMode = false});

  Widget _adminRoomListCard(RoomInfo room);

  Widget _adminRoomCompactCard(RoomInfo room);

  Future<void> _confirmAndDeleteRoom(RoomInfo room);

  Widget _roomSlotUsageBar(RoomInfo room);

  Widget _roomCard(RoomInfo room, {bool adminMode = false});

  Widget _slotAvailabilityCard(
    SlotAvailability slot, {
    required bool selected,
    required bool forAdmin,
    VoidCallback? onTap,
  });

  Widget _groupCard(StudyGroupInfo group);

  Widget _disabledAction(String label, Color color);

  Widget _createGroupCard();

  Widget _notificationItem(AppNotification n);

  Widget _cancelItem(RoomRequestInfo request);

  Widget _approvalItem(RoomRequestInfo request);

  Widget _hero({
    required String label,
    required String title,
    required String subtitle,
    required List<(String, String, Color)> stats,
    Color accent = AppPalette.accent,
  });

  Widget _statGrid(List<Widget> cards);

  Widget _statCard(
    String icon,
    String value,
    String label,
    String change,
    Color color, {
    bool down = false,
  });

  Widget _barChart();

  Widget _legend(Color color, String label);

  Widget _tableCard({
    required List<String> headers,
    required List<int> flexes,
    required List<List<Widget>> rows,
  });

  Widget _tableRow(
    List<Widget> cells,
    List<int> flexes, {
    bool header = false,
  });

  Widget _statusFromText(String status, {String? activeLabel});

  Widget _emptyState(String title, String subtitle);

  Widget _pageHeader(String title, String subtitle);

  Widget _sectionHeader(
    String title, {
    String? action,
    VoidCallback? onAction,
  });

  Widget _chips(
    List<String> values,
    String active,
    ValueChanged<String> onChanged,
  );

  Widget _responsiveGrid({
    required double minTileWidth,
    required double aspectRatio,
    required List<Widget> children,
    double bottom = 0,
  });

  Widget _miniInfo(
    String label,
    String value, {
    Color? color,
    bool small = false,
  });

  Widget _tag(String tag);

  Widget _gradientButton(String text, VoidCallback? onTap);

  Widget _outlineButton(String text, VoidCallback onTap);

  Widget _dangerOutlineButton(String text, VoidCallback onTap);

  Widget _disabledButton(String text);

  Widget _actionButton(String text, Color color, VoidCallback onTap);

  Widget _smallIcon(String text, {VoidCallback? onTap});

  Widget _iconAction(String text, {required VoidCallback onTap});

  Widget _topIcon(String icon, {bool showDot = false, VoidCallback? onTap});

  Widget _avatar(String initials, {double size = 36, double radius = 10});

  Widget _userCell(String initials, String name, String email);

  Widget _userMini(String initials, String name);

  Widget _twoLine(String title, String sub);

  Widget _plain(String text);

  Widget _roleTag(String text, Color color);

  Widget _statusPill(String text, Color color);

  Widget _profileMetric(String value, String label);

  Widget _settingItem(
    String icon,
    String label,
    Color color, {
    bool danger = false,
    VoidCallback? onTap,
  });

  Widget _fieldLabel(String text);

  Widget _fakeInput(String text, {bool muted = false});

  Widget _textInput(
    TextEditingController controller,
    String hint, {
    TextInputType? keyboardType,
  });

  InputDecoration _inputDecoration(String hint);

  Widget _toast(String message);

  Widget _gradientText(
    String text, {
    double size = 18,
    FontWeight weight = FontWeight.w700,
  });

  Widget _heading(String text, {double size = 18});

  TextStyle _body({
    double size = 14,
    Color color = AppPalette.text,
    FontWeight weight = FontWeight.w400,
    double height = 1.35,
  });
}

class _UniSpaceDashboardState extends _DashboardStateBase
    with
        _DashboardCoreSection,
        _DashboardShellSection,
        _StudentHomeSection,
        _StudentPagesSection,
        _TeacherOverviewSection,
        _TeacherAssignedRoomsSection,
        _TeacherScheduleSection,
        _AdminOverviewSection,
        _AdminManagementSection,
        _AdminBookingMonitorSection,
        _BookingActionsSection,
        _GroupActionsSection,
        _ManagementActionsSection,
        _RoomCardsSection,
        _CommunityCardsSection,
        _DashboardVisualsSection,
        _DashboardControlsSection {}
