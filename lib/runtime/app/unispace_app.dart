part of 'package:unispace/app/unispace_runtime.dart';

const String kAdminEmail = 'mdjakaria111016@gmail.com';

class UniSpaceApp extends StatefulWidget {
  const UniSpaceApp({super.key});

  @override
  State<UniSpaceApp> createState() => _UniSpaceAppState();
}

class _UniSpaceAppState extends State<UniSpaceApp> {
  AuthSession? _session;
  bool _checkingSession = true;

  @override
  void initState() {
    super.initState();
    _loadExistingSession();
  }

  String _nameFromEmail(String email, UniRole role) {
    final local = email
        .split('@')
        .first
        .replaceAll(RegExp(r'[._-]+'), ' ')
        .trim();
    if (local.isEmpty) return role.defaultName;
    return local
        .split(RegExp(r'\s+'))
        .map(
          (part) => part.isEmpty
              ? part
              : '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  Future<AuthSession> _sessionFromUser(User user) async {
    final email = user.email ?? '';
    final metadataRole = detectRoleFromName(
      user.userMetadata?['role']?.toString(),
    );
    final fallbackRole = email.toLowerCase().trim() == kAdminEmail
        ? UniRole.admin
        : metadataRole ?? UniRole.student;
    try {
      final profile = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (profile != null) {
        final role =
            detectRoleFromName(profile['role']?.toString()) ?? fallbackRole;
        return AuthSession(
          id: user.id,
          fullName:
              (profile['full_name']?.toString().trim().isNotEmpty ?? false)
              ? profile['full_name'].toString()
              : _nameFromEmail(email, role),
          email: profile['email']?.toString() ?? email,
          role: role,
          department: profile['department']?.toString(),
          profileId: profile['profile_id']?.toString(),
          phone: profile['phone']?.toString(),
        );
      }
    } catch (_) {
      // Fall back to auth metadata if database profile is not ready yet.
    }
    final fullName = (user.userMetadata?['full_name'] as String?)?.trim();
    return AuthSession(
      id: user.id,
      fullName: fullName == null || fullName.isEmpty
          ? _nameFromEmail(email, fallbackRole)
          : fullName,
      email: email,
      role: fallbackRole,
      department: user.userMetadata?['department']?.toString(),
      profileId: user.userMetadata?['profile_id']?.toString(),
      phone: user.userMetadata?['phone']?.toString(),
    );
  }

  Future<void> _loadExistingSession() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null && user.email != null) {
      _session = await _sessionFromUser(user);
    }
    if (mounted) setState(() => _checkingSession = false);
  }

  Future<void> _completeAuth(User user) async {
    final session = await _sessionFromUser(user);
    if (mounted) setState(() => _session = session);
  }

  Future<void> _signOut() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) setState(() => _session = null);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniSpace',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppPalette.bg,
        textTheme: GoogleFonts.dmSansTextTheme(
          ThemeData.dark().textTheme,
        ).apply(bodyColor: AppPalette.text, displayColor: AppPalette.text),
        colorScheme: const ColorScheme.dark(
          primary: AppPalette.accent,
          secondary: AppPalette.accent2,
          surface: AppPalette.surface,
          error: AppPalette.danger,
        ),
      ),
      home: _checkingSession
          ? const AuthLoadingScreen()
          : _session == null
          ? AuthScreen(onAuthenticated: _completeAuth)
          : UniSpaceDashboard(user: _session!, onSignOut: _signOut),
    );
  }
}
