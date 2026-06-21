part of 'package:unispace/app/unispace_runtime.dart';

class _SurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool clip;
  final bool dashed;
  final VoidCallback? onTap;
  final Color borderColor;

  const _SurfaceCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.clip = false,
    this.dashed = false,
    this.onTap,
    this.borderColor = AppPalette.border,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppPalette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: dashed ? 1.2 : 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: clip
            ? ClipRRect(borderRadius: BorderRadius.circular(20), child: card)
            : card,
      ),
    );
  }
}

int _asInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double _asDouble(dynamic value, [double fallback = 0]) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

List<String> _asStringList(dynamic value) {
  if (value is List) return value.map((e) => e.toString()).toList();
  if (value is String)
    return value
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  return const [];
}

String _tagLabel(String raw) {
  final l = raw.toLowerCase();
  if (l.contains('wifi')) return '📶 WiFi';
  if (l.contains('computer')) return '🖥️ Computers';
  if (l.contains('projector')) return '📽️ Projector';
  if (l.contains('mic') || l.contains('sound')) return '🎤 Audio';
  if (l.contains('ac')) return '❄️ AC';
  if (l.contains('whiteboard')) return '🖊️ Whiteboard';
  return raw;
}

String _firstNonEmpty(List<Object?> values) {
  for (final value in values) {
    final text = value?.toString().trim();
    if (text != null && text.isNotEmpty) return text;
  }
  return '';
}

String _iconForRoom(String name, List<String> tags) {
  final text = ('$name ${tags.join(' ')}').toLowerCase();
  if (text.contains('computer') || text.contains('lab')) return '🖥️';
  if (text.contains('seminar')) return '📚';
  if (text.contains('research') || text.contains('science')) return '🔬';
  if (text.contains('media')) return '🎥';
  if (text.contains('math')) return '➕';
  if (text.contains('discussion')) return '💬';
  return '🏛️';
}

List<Color> _colorsForRoom(String name) {
  final palettes = const [
    [Color(0xFF1A237E), Color(0xFF283593)],
    [Color(0xFF1B5E20), Color(0xFF2E7D32)],
    [Color(0xFF4A148C), Color(0xFF6A1B9A)],
    [Color(0xFFBF360C), Color(0xFFE64A19)],
    [Color(0xFF006064), Color(0xFF00838F)],
    [Color(0xFF33691E), Color(0xFF558B2F)],
  ];
  return palettes[name.hashCode.abs() % palettes.length];
}

String _shortTime(String time) {
  if (time.isEmpty) return '';
  final parts = time.split(':');
  if (parts.length < 2) return time;
  final h = int.tryParse(parts[0]) ?? 0;
  final m = parts[1];
  final hour = h == 0
      ? 12
      : h > 12
      ? h - 12
      : h;
  final suffix = h >= 12 ? 'PM' : 'AM';
  return m == '00' ? '$hour $suffix' : '$hour:$m $suffix';
}

String _dateDisplay(String value) {
  final date = DateTime.tryParse(value);
  if (date == null) return value;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final d = DateTime(date.year, date.month, date.day);
  if (d == today) return 'Today';
  if (d == today.add(const Duration(days: 1))) return 'Tomorrow';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}

String _relativeTime(DateTime value) {
  final diff = DateTime.now().difference(value);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
  if (diff.inHours < 24) return '${diff.inHours} hours ago';
  return '${diff.inDays} days ago';
}

String _isoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

String _inviteCode() {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final rand = math.Random.secure();
  return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
}

String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((e) => e.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'US';
  if (parts.length == 1)
    return parts.first
        .substring(0, math.min(2, parts.first.length))
        .toUpperCase();
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

Color _roleColor(UniRole role) => switch (role) {
  UniRole.student => AppPalette.accent,
  UniRole.teacher => AppPalette.accent3,
  UniRole.admin => AppPalette.accent2,
};

String _statusLabel(String status) => switch (status) {
  'confirmed' => '● Confirmed',
  'active' => '● Active',
  'pending' => '◌ Pending',
  'cancellation_pending' => '◌ Cancellation Pending',
  'completed' => '● Completed',
  'cancelled' => '✕ Cancelled',
  'released' => '● Released',
  'approved' => '● Approved',
  'rejected' => '✕ Rejected',
  _ => status,
};

String _weekday(DateTime d) =>
    const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d.weekday - 1];

String _friendlyError(Object e) {
  final msg = e
      .toString()
      .replaceFirst('Exception: ', '')
      .replaceFirst('PostgrestException(message: ', '');
  if (msg.length > 120) return '${msg.substring(0, 120)}…';
  return msg;
}
