# UniSpace Architecture Guide

## What runs now

`lib/main.dart` is deliberately small. It initializes Flutter and Supabase, applies the existing system UI configuration, and starts `UniSpaceApp`.

The currently running application code is organized under `lib/runtime/`. The original app relied on many private methods and shared mutable dashboard state inside one file. To preserve every existing callback, Supabase query, widget value, color, size, and layout, the runtime files are joined by one Dart library: `lib/app/unispace_runtime.dart`.

This library uses Dart `part` files. A part file is a normal source file that shares the same private names with its parent library. That is why `_rooms`, `_loadAll`, and the existing private dashboard helper methods can be separated without changing behavior.

## Folder map

```text
lib/
├── main.dart                              # Flutter + Supabase bootstrap only
├── app/
│   └── unispace_runtime.dart              # Runtime library entry / imports
├── runtime/
│   ├── app/
│   │   ├── unispace_app.dart              # MaterialApp and session handling
│   │   └── app_palette.dart               # Existing color palette
│   ├── auth/
│   │   ├── auth_models.dart               # UniRole, AuthSession, AuthView
│   │   └── auth_screens.dart              # Login / signup flow
│   ├── shared/
│   │   ├── domain/unispace_models.dart    # Rooms, bookings, groups, events, users
│   │   ├── data/unispace_repository.dart  # Supabase reads and write actions
│   │   └── widgets/dashboard_primitives.dart # Shared card and helper primitives
│   └── dashboard/
│       ├── unispace_dashboard.dart        # Dashboard state and section wiring
│       └── sections/
│           ├── dashboard_core.dart        # Realtime, loading, common state helpers
│           ├── dashboard_shell.dart       # App shell, navigation, top bar
│           ├── student_home.dart          # Student dashboard overview
│           ├── student_pages.dart         # Rooms, bookings, groups, profile
│           ├── teacher_overview.dart      # Teacher dashboard and filters
│           ├── teacher_assigned_rooms.dart # Assigned room cards
│           ├── teacher_schedule.dart      # Events and cancellation workflow
│           ├── admin_overview.dart        # Admin dashboard and activity
│           ├── admin_management.dart      # Users, rooms, events
│           ├── admin_booking_monitor.dart # Booking monitor and filters
│           ├── booking_actions.dart       # Student booking dialog and slip
│           ├── group_actions.dart         # Group create/edit/join dialogs
│           ├── management_actions.dart    # Admin room/user dialogs
│           ├── room_cards.dart            # Room display components
│           ├── community_cards.dart       # Group, notification, request components
│           ├── dashboard_visuals.dart     # Charts and summary visuals
│           └── dashboard_controls.dart    # Shared tables, controls, text styles
└── features/, core/, app/theme/           # Pre-existing AI-generated modular prototype
```

## Role flow

- **Student**: student home → room browsing → seat booking → bookings → groups → notifications → profile.
- **Teacher**: teacher dashboard → assigned rooms/schedules → booking and cancellation workflows → events → profile.
- **Admin**: admin dashboard → users → rooms → events → booking monitor → profile.

## Important preservation decision

The repository already included a second, feature-based prototype under `lib/features/`, `lib/core/`, and `lib/app/theme/`. It is not imported by the original `main.dart`; wiring it into the live app would risk replacing working Supabase flows and changing visible behavior. It is therefore left untouched. The files under `lib/runtime/` are the refactored, behavior-preserving source used by the app.

## Suggested reading order

1. Start at `lib/main.dart`.
2. Read `lib/runtime/app/unispace_app.dart` to understand authentication/session decisions.
3. Read `lib/runtime/shared/domain/unispace_models.dart` to learn the data objects.
4. Read `lib/runtime/shared/data/unispace_repository.dart` to see all Supabase operations.
5. Follow the relevant role section in `lib/runtime/dashboard/sections/`.

## Verification performed

- The original methods were moved without editing their bodies.
- The original app-level imports were retained in the runtime library.
- The old `main.dart` bootstrap configuration was retained in the new minimal `main.dart`.
- The repository, SQL setup files, assets, and pre-existing prototype code remain present.

The execution environment used for this refactor does not contain Flutter or Dart, so a local `flutter analyze`, `flutter test`, and device run are still required before submission.
