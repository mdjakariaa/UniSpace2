part of 'package:unispace/app/unispace_runtime.dart';

mixin _CommunityCardsSection on _DashboardStateBase {
  Widget _groupCard(StudyGroupInfo group) {
    final isOpen = !group.isFull && group.status == 'active';
    return _SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: FutureBuilder<String>(
        future: _repo.groupUserStatus(group.id),
        builder: (context, snapshot) {
          final status = snapshot.data ?? 'loading';
          Widget action;
          if (status == 'admin') {
            action = Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _gradientButton(
                        'Join Requests',
                        () => _showJoinRequestsSheet(group),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _outlineButton(
                        'Members',
                        () => _showMembersSheet(group),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _outlineButton(
                        'Edit Group',
                        () => _showEditGroupDialog(group),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _dangerOutlineButton(
                        'Delete Group',
                        () => _confirmDeleteGroup(group),
                      ),
                    ),
                  ],
                ),
              ],
            );
          } else if (status == 'member') {
            action = _disabledAction('Already Joined', AppPalette.accent3);
          } else if (status == 'pending') {
            action = _disabledAction('Request Pending', AppPalette.warn);
          } else if (!isOpen) {
            action = _disabledAction('Group Full', AppPalette.warn);
          } else {
            action = Row(
              children: [
                Expanded(
                  child: _gradientButton(
                    'Request to Join',
                    () => _showJoinRequestDialog(group),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _outlineButton(
                    'Members',
                    () => _showMembersSheet(group),
                  ),
                ),
              ],
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppPalette.accent.withOpacity(0.15),
                              AppPalette.accent2.withOpacity(0.15),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('👥', style: TextStyle(fontSize: 22)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _heading(group.name, size: 15),
                            const SizedBox(height: 2),
                            Text(
                              group.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: _body(size: 12, color: AppPalette.text2),
                            ),
                          ],
                        ),
                      ),
                      _statusPill(
                        isOpen ? 'Open' : 'Full',
                        isOpen ? AppPalette.accent3 : AppPalette.warn,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Text(
                        '📅 ${group.displayDate}',
                        style: _body(size: 12, color: AppPalette.text2),
                      ),
                      Text(
                        '🕓 ${group.timeSlot}',
                        style: _body(size: 12, color: AppPalette.text2),
                      ),
                      Text(
                        '👤 Admin: ${group.adminName}',
                        style: _body(size: 12, color: AppPalette.text2),
                      ),
                      Text(
                        '📍 ${group.roomName}',
                        style: _body(size: 12, color: AppPalette.text2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Members',
                                  style: _body(
                                    size: 11,
                                    color: AppPalette.text3,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${group.memberCount}/${group.maxMembers}',
                                  style: _body(
                                    size: 11,
                                    color: AppPalette.accent,
                                    weight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                minHeight: 6,
                                value: group.maxMembers == 0
                                    ? 0
                                    : (group.memberCount / group.maxMembers)
                                          .clamp(0.0, 1.0),
                                backgroundColor: AppPalette.surface2,
                                color: isOpen
                                    ? AppPalette.accent
                                    : AppPalette.warn,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (constraints.maxHeight.isFinite)
                    const Spacer()
                  else
                    const SizedBox(height: 20),
                  action,
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _disabledAction(String label, Color color) => Container(
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: color.withOpacity(0.25)),
    ),
    child: Text(
      label,
      style: _body(size: 13, color: color, weight: FontWeight.w800),
    ),
  );

  Widget _createGroupCard() => _SurfaceCard(
    padding: const EdgeInsets.all(28),
    dashed: true,
    onTap: _showCreateGroupDialog,
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('＋', style: _body(size: 32, color: AppPalette.text)),
          const SizedBox(height: 12),
          Text(
            'Create a New Study Group',
            style: _body(
              size: 14,
              color: AppPalette.text2,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Invite classmates & book a room',
            style: _body(size: 12, color: AppPalette.text3),
          ),
        ],
      ),
    ),
  );

  Widget _notificationItem(AppNotification n) {
    final color = switch (n.type) {
      'booking_confirmed' => AppPalette.accent3,
      'booking_cancelled' => AppPalette.danger,
      'group_invite' => AppPalette.accent,
      'group_join_request' => AppPalette.warn,
      'request_approved' => AppPalette.accent3,
      'request_rejected' => AppPalette.danger,
      'reminder' => AppPalette.warn,
      _ => AppPalette.accent,
    };
    final icon = switch (n.type) {
      'booking_confirmed' => '✅',
      'booking_cancelled' => '❌',
      'group_invite' => '👥',
      'group_join_request' => '📝',
      'request_approved' => '✅',
      'request_rejected' => '✕',
      'reminder' => '🔔',
      _ => '🔔',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: n.isRead
            ? null
            : () => _runAction(
                () => _repo.markNotificationRead(n.id),
                'Marked as read',
              ),
        child: _SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          borderColor: !n.isRead
              ? AppPalette.accent.withOpacity(0.35)
              : AppPalette.border,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!n.isRead)
                Container(
                  width: 3,
                  height: 48,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: AppPalette.accent,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(icon, style: const TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title,
                      style: _body(size: 14, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      n.body,
                      style: _body(
                        size: 12,
                        color: AppPalette.text2,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _relativeTime(n.createdAt),
                      style: _body(size: 11, color: AppPalette.text3),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cancelItem(RoomRequestInfo request) {
    final color = request.status == 'approved'
        ? AppPalette.accent3
        : request.status == 'rejected'
        ? AppPalette.danger
        : AppPalette.warn;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _SurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                request.status == 'approved'
                    ? '✅'
                    : request.status == 'rejected'
                    ? '❌'
                    : '🕐',
                style: const TextStyle(fontSize: 20),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${request.roomName} — ${request.createdAt}',
                    style: _body(size: 14, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${request.bookingDate} • ${request.timeSlot}',
                    style: _body(
                      size: 12,
                      color: AppPalette.accent3,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    request.reason,
                    style: _body(size: 12, color: AppPalette.text2),
                  ),
                ],
              ),
            ),
            _statusPill(_statusLabel(request.status), color),
          ],
        ),
      ),
    );
  }

  Widget _approvalItem(RoomRequestInfo request) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _SurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppPalette.warn.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('🏫', style: TextStyle(fontSize: 20)),
            ),
            SizedBox(
              width: 540,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${request.roomName} — requested by ${request.requesterName}',
                    style: _body(size: 14, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${request.bookingDate} • ${request.timeSlot}',
                    style: _body(
                      size: 12,
                      color: AppPalette.accent3,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    request.reason,
                    style: _body(size: 12, color: AppPalette.text2),
                  ),
                ],
              ),
            ),
            _actionButton(
              '✅ Approve',
              AppPalette.accent3,
              () => _runAction(
                () => _repo.decideRequest(request.id, true),
                '✅ Approved! Room released to students.',
              ),
            ),
            _actionButton(
              '✕ Reject',
              AppPalette.danger,
              () => _runAction(
                () => _repo.decideRequest(request.id, false),
                '✕ Request rejected. Room stays unavailable.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
