part of 'package:unispace/app/unispace_runtime.dart';

mixin _DashboardShellSection on _DashboardStateBase {
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;
        final showHeader =
            (_role == UniRole.student && _page == 'home') ||
            (_role == UniRole.teacher && _page == 'teacher-dashboard') ||
            (_role == UniRole.admin && _page == 'admin-dashboard');
        return Scaffold(
          body: Stack(
            children: [
              Column(
                children: [
                  if (showHeader) _topBar(isDesktop: isDesktop),
                  Expanded(
                    child: SafeArea(
                      top: !showHeader,
                      bottom: false,
                      child: RefreshIndicator(
                        onRefresh: () => _loadAll(),
                        color: AppPalette.accent,
                        backgroundColor: AppPalette.surface,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: SingleChildScrollView(
                            key: ValueKey(
                              '$_page-$_loading-${_rooms.length}-${_bookings.length}-${_requests.length}',
                            ),
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(
                              isDesktop ? 28 : 18,
                              isDesktop ? 28 : 18,
                              isDesktop ? 28 : 18,
                              isDesktop ? 28 : 18,
                            ),
                            child: _loading ? _loadingView() : _pageBody(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(right: 24, bottom: 24, child: _toastOverlay()),
            ],
          ),
          bottomNavigationBar: _bottomNavFooter(isDesktop: isDesktop),
        );
      },
    );
  }

  Widget _toastOverlay() {
    return AnimatedSlide(
      duration: const Duration(milliseconds: 260),
      offset: _toastVisible ? Offset.zero : const Offset(0, 0.3),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 260),
        opacity: _toastVisible ? 1 : 0,
        child: IgnorePointer(
          ignoring: !_toastVisible,
          child: _toastMessage == null
              ? const SizedBox.shrink()
              : _toast(_toastMessage!),
        ),
      ),
    );
  }

  List<NavEntry> _navItems(UniRole role) {
    switch (role) {
      case UniRole.student:
        return [
          const NavEntry(
            'home',
            '🏠',
            'Home',
            iconData: Icons.home_rounded,
            inactiveIconData: Icons.home_outlined,
          ),
          const NavEntry(
            'rooms',
            '🚪',
            'Browse Rooms',
            iconData: Icons.meeting_room_rounded,
            inactiveIconData: Icons.meeting_room_outlined,
          ),
          const NavEntry(
            'bookings',
            '📅',
            'My Bookings',
            iconData: Icons.calendar_month_rounded,
            inactiveIconData: Icons.calendar_month_outlined,
          ),
          const NavEntry(
            'groups',
            '👥',
            'Group Study',
            iconData: Icons.groups_rounded,
            inactiveIconData: Icons.groups_outlined,
          ),
          const NavEntry(
            'student-events',
            '📅',
            'Events',
            iconData: Icons.event_rounded,
            inactiveIconData: Icons.event_outlined,
          ),
        ];
      case UniRole.teacher:
        return [
          const NavEntry(
            'teacher-dashboard',
            '📊',
            'Dashboard',
            iconData: Icons.dashboard_rounded,
            inactiveIconData: Icons.dashboard_outlined,
          ),
          const NavEntry(
            'teacher-rooms',
            'Rooms',
            'Browse Rooms',
            iconData: Icons.meeting_room_rounded,
            inactiveIconData: Icons.meeting_room_outlined,
          ),
          const NavEntry(
            'teacher-assigned-rooms',
            '🏫',
            'Assigned Rooms',
            iconData: Icons.meeting_room_rounded,
            inactiveIconData: Icons.meeting_room_outlined,
          ),
          const NavEntry(
            'teacher-events',
            '📅',
            'Events',
            iconData: Icons.event_rounded,
            inactiveIconData: Icons.event_outlined,
          ),
        ];
      case UniRole.admin:
        return [
          const NavEntry(
            'admin-dashboard',
            '📊',
            'Dashboard',
            iconData: Icons.dashboard_rounded,
            inactiveIconData: Icons.dashboard_outlined,
          ),
          const NavEntry(
            'admin-users',
            '👥',
            'User Management',
            iconData: Icons.people_rounded,
            inactiveIconData: Icons.people_outline_rounded,
          ),
          const NavEntry(
            'admin-rooms',
            '🚪',
            'Room Management',
            iconData: Icons.meeting_room_rounded,
            inactiveIconData: Icons.meeting_room_outlined,
          ),
          const NavEntry(
            'admin-events',
            '📅',
            'Events',
            iconData: Icons.event_rounded,
            inactiveIconData: Icons.event_outlined,
          ),
          const NavEntry(
            'admin-monitor',
            '📡',
            'Booking Monitor',
            iconData: Icons.monitor_heart_rounded,
            inactiveIconData: Icons.monitor_heart_outlined,
          ),
        ];
    }
  }

  Widget _bottomNavFooter({required bool isDesktop}) {
    final navItems = _navItems(_role);
    return SafeArea(
      top: false,
      child: Container(
        height: isDesktop ? 78 : 82,
        decoration: BoxDecoration(
          color: AppPalette.surface,
          border: const Border(top: BorderSide(color: AppPalette.border)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 18,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 28 : 4,
          vertical: isDesktop ? 10 : 8,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: navItems
              .map((item) => _bottomNavTile(item, isDesktop: isDesktop))
              .toList(),
        ),
      ),
    );
  }

  Widget _bottomNavTile(NavEntry item, {required bool isDesktop}) {
    final active = _page == item.id;
    final labelSize = isDesktop
        ? 12.0
        : (_navItems(_role).length >= 6 ? 9.0 : 10.0);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _navigate(item.id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: EdgeInsets.symmetric(horizontal: isDesktop ? 4 : 2),
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 8 : 3,
            vertical: active ? 7 : 6,
          ),
          decoration: BoxDecoration(
            color: active
                ? AppPalette.accent.withOpacity(0.13)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active
                  ? AppPalette.accent.withOpacity(0.35)
                  : Colors.transparent,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  item.iconData != null
                      ? Icon(
                          active
                              ? item.iconData
                              : (item.inactiveIconData ?? item.iconData),
                          size: isDesktop ? 22 : 20,
                          color: active ? AppPalette.accent : AppPalette.text2,
                        )
                      : Text(
                          item.icon,
                          style: TextStyle(fontSize: isDesktop ? 19 : 17),
                        ),
                  if (item.badge != null)
                    Positioned(
                      right: -10,
                      top: -7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: item.badgeColor ?? AppPalette.danger,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppPalette.surface,
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          item.badge!,
                          style: _body(
                            size: 8.5,
                            color: Colors.white,
                            weight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                item.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: _body(
                  size: labelSize,
                  height: 1.05,
                  color: active ? AppPalette.accent : AppPalette.text2,
                  weight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar({required bool isDesktop}) {
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 28 : 14),
      decoration: const BoxDecoration(
        color: AppPalette.surface,
        border: Border(bottom: BorderSide(color: AppPalette.border)),
      ),
      child: Row(
        children: [
          _logoHeader(),
          const Spacer(),
          if (isDesktop) ...[_searchBar(), const SizedBox(width: 10)],
          _topIcon(
            '🔔',
            showDot: _unreadCount > 0,
            onTap: () => _navigate('notifications'),
          ),
          const SizedBox(width: 10),
          _topIcon('↻', onTap: () => _loadAll()),
          const SizedBox(width: 10),
          _profileMenuButton(),
        ],
      ),
    );
  }

  Widget _logoHeader() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: AppPalette.mainGradient,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Text('🏛️', style: TextStyle(fontSize: 18)),
      ),
      const SizedBox(width: 10),
      _gradientText('UniSpace', size: 22, weight: FontWeight.w800),
    ],
  );

  Widget _profileMenuButton() {
    return PopupMenuButton<String>(
      tooltip: 'Profile',
      color: AppPalette.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 12,
      offset: const Offset(0, 46),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppPalette.border),
      ),
      onSelected: (value) {
        if (value == 'profile') _navigate('profile');
        if (value == 'logout') widget.onSignOut();
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Row(
            children: [
              _avatar(widget.user.initials, size: 34, radius: 9),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.user.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _body(size: 13, weight: FontWeight.w800),
                    ),
                    Text(
                      widget.user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _body(size: 11, color: AppPalette.text2),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.user.role.emojiLabel,
                      style: _body(
                        size: 11,
                        color: AppPalette.accent3,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'profile',
          child: Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                color: AppPalette.accent,
                size: 18,
              ),
              const SizedBox(width: 10),
              Text(
                'Open Profile',
                style: _body(size: 13, weight: FontWeight.w700),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              const Icon(
                Icons.logout_rounded,
                color: AppPalette.danger,
                size: 18,
              ),
              const SizedBox(width: 10),
              Text(
                'Log Out',
                style: _body(
                  size: 13,
                  color: AppPalette.danger,
                  weight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppPalette.border),
        ),
        child: _avatar(widget.user.initials, size: 30, radius: 7),
      ),
    );
  }

  Widget _searchBar() => Container(
    width: 260,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: AppPalette.surface2,
      border: Border.all(color: AppPalette.border),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        Text('🔍', style: _body(size: 13, color: AppPalette.text3)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Search rooms, groups…',
            overflow: TextOverflow.ellipsis,
            style: _body(size: 13, color: AppPalette.text3),
          ),
        ),
      ],
    ),
  );

  Widget _loadingView() => SizedBox(
    height: 420,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppPalette.accent),
          const SizedBox(height: 16),
          Text(
            'Loading live UniSpace data…',
            style: _body(color: AppPalette.text2),
          ),
        ],
      ),
    ),
  );

  Widget _pageBody() {
    if (_error != null) return _errorPanel();
    switch (_page) {
      case 'home':
        return _studentHome();
      case 'rooms':
        return _roomsPage();
      case 'bookings':
        return _myBookingsPage();
      case 'groups':
        return _groupsPage();
      case 'student-events':
        return _studentEventsPage();
      case 'notifications':
        return _notificationsPage();
      case 'profile':
        return _profilePage();
      case 'teacher-dashboard':
        return _teacherDashboard();
      case 'teacher-rooms':
        return _roomsPage();
      case 'teacher-assigned-rooms':
        return _teacherAssignedRoomsPage();
      case 'teacher-events':
        return _teacherEventsPage();
      case 'teacher-bookings':
        return _teacherBookings();
      case 'teacher-cancel':
        return _teacherCancelRequests();
      case 'admin-dashboard':
        return _adminDashboard();
      case 'admin-users':
        return _adminUsers();
      case 'admin-rooms':
        return _adminRooms();
      case 'admin-events':
        return _adminEventsPage();
      case 'admin-monitor':
        return _adminMonitor();
      default:
        return _studentHome();
    }
  }

  Widget _errorPanel() {
    return _SurfaceCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading('Backend setup needed', size: 22),
          const SizedBox(height: 8),
          Text(
            'The UI is ready, but Supabase returned an error. Run supabase/setup_unispace_full.sql in Supabase SQL Editor, then pull to refresh.',
            style: _body(color: AppPalette.text2, height: 1.5),
          ),
          const SizedBox(height: 12),
          Text(
            _error!,
            style: _body(size: 12, color: AppPalette.warn, height: 1.4),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 160,
            child: _gradientButton('Retry', () => _loadAll()),
          ),
        ],
      ),
    );
  }
}
