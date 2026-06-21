/// Runtime library for the original UniSpace application.
///
/// The app was originally generated in one large file. It is intentionally kept
/// as one library and divided into focused parts so its private state, callbacks,
/// and UI behavior remain unchanged while the source becomes easier to navigate.
library unispace_runtime;

import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part '../runtime/app/unispace_app.dart';
part '../runtime/app/app_palette.dart';
part '../runtime/auth/auth_models.dart';
part '../runtime/auth/auth_screens.dart';
part '../runtime/shared/domain/unispace_models.dart';
part '../runtime/shared/data/unispace_repository.dart';
part '../runtime/dashboard/unispace_dashboard.dart';
part '../runtime/dashboard/sections/dashboard_core.dart';
part '../runtime/dashboard/sections/dashboard_shell.dart';
part '../runtime/dashboard/sections/student_home.dart';
part '../runtime/dashboard/sections/student_pages.dart';
part '../runtime/dashboard/sections/teacher_overview.dart';
part '../runtime/dashboard/sections/teacher_assigned_rooms.dart';
part '../runtime/dashboard/sections/teacher_schedule.dart';
part '../runtime/dashboard/sections/admin_overview.dart';
part '../runtime/dashboard/sections/admin_management.dart';
part '../runtime/dashboard/sections/admin_booking_monitor.dart';
part '../runtime/dashboard/sections/booking_actions.dart';
part '../runtime/dashboard/sections/group_actions.dart';
part '../runtime/dashboard/sections/management_actions.dart';
part '../runtime/dashboard/sections/room_cards.dart';
part '../runtime/dashboard/sections/community_cards.dart';
part '../runtime/dashboard/sections/dashboard_visuals.dart';
part '../runtime/dashboard/sections/dashboard_controls.dart';
part '../runtime/shared/widgets/dashboard_primitives.dart';
