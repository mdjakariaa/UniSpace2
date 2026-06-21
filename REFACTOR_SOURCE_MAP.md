# Refactor source map

The following sections were copied from the original `lib/main.dart` without modifying their method bodies.

| New file | Original source range | Original content SHA-256 |
|---|---|---|
| `lib/runtime/app/unispace_app.dart` | `lib/main.dart:12, 33-158` | `66b1b540545dee6ba350d87e64e91803bdf173a0b87765ea8069c92aca37bdda` |
| `lib/runtime/app/app_palette.dart` | `lib/main.dart:160-181` | `414a9c5e3eb76bb1cbdf300321b852b1ad47d98a32fe00ad58d9d328ce8dafd7` |
| `lib/runtime/auth/auth_models.dart` | `lib/main.dart:183-270` | `7de28cb3f845169c75131e113e64c2230befaba7d4556c9a138dab1010631c0a` |
| `lib/runtime/auth/auth_screens.dart` | `lib/main.dart:272-923` | `893f1cf3a0707d11b82eb73394946dd993f8d679987cdbaf43709136f6c97c6a` |
| `lib/runtime/shared/domain/unispace_models.dart` | `lib/main.dart:925-1761` | `1767178ba736e2f2669e8ab8ab33e8478200bd55277de59d3717d94b60bee8bf` |
| `lib/runtime/shared/data/unispace_repository.dart` | `lib/main.dart:1763-2299` | `f07db026d7ae7573189e5c33928f3abd7b330a167e995716ff73ad915291b52f` |
| `lib/runtime/dashboard/sections/dashboard_core.dart` | `lib/main.dart:2372-2776` | `6c22f90d6bc09aaaaa6e6a501c25273847b6157d428e3689a06bc1f812312d4a` |
| `lib/runtime/dashboard/sections/dashboard_shell.dart` | `lib/main.dart:2778-3345` | `f2c44e6bf7124abaf48c12378372be0893bd41edad1bff3511cae1b9634a91bb` |
| `lib/runtime/dashboard/sections/student_home.dart` | `lib/main.dart:3346-4217` | `7a63db5fcf820e8ac73826940f81f51bc5d6d6b2943013e809185154a1e01a7a` |
| `lib/runtime/dashboard/sections/student_pages.dart` | `lib/main.dart:4218-4601` | `ad69c6cf038432f4ffde8f372ba4f8cd0c06e5635ff3d6a543015b0bf655d7fa` |
| `lib/runtime/dashboard/sections/teacher_overview.dart` | `lib/main.dart:4602-5289` | `623c36ee58e5a216cdd209f538f9ec634f3afa17733d8d1f02776c545b6278da` |
| `lib/runtime/dashboard/sections/teacher_assigned_rooms.dart` | `lib/main.dart:5290-5707` | `8bf11183b434ed0c8f102f4704e23214bc9df1dafeb5bd73fddeff311d8697de` |
| `lib/runtime/dashboard/sections/teacher_schedule.dart` | `lib/main.dart:5708-6137` | `140b67573822b8eb3910f3051bd81994c550cd020e1b4181f057da33dcc244e7` |
| `lib/runtime/dashboard/sections/admin_overview.dart` | `lib/main.dart:6138-6868` | `f8335374f251b748b091ee4e90a2b841df2108e36d79c41b215fd2d78dca0eaf` |
| `lib/runtime/dashboard/sections/admin_management.dart` | `lib/main.dart:6869-7391` | `e7bb9e38d3826985da4fb04b3ff0c0c33c1dee62db6281dbb07d9c160cc057d0` |
| `lib/runtime/dashboard/sections/admin_booking_monitor.dart` | `lib/main.dart:7392-8143` | `0d55d6bb31b3f930a554594f28c9a4acdde2c6ca50232218358ff51762e11d54` |
| `lib/runtime/dashboard/sections/booking_actions.dart` | `lib/main.dart:8144-8513` | `441fe3a40f750ede86ec04201ba23029b3b706e70b18f454075045d695a0bbc8` |
| `lib/runtime/dashboard/sections/group_actions.dart` | `lib/main.dart:8514-9417` | `8fd1dd8cd7a26bdfde2bdd3fb55c17007a50e2fb2ebd33d4224c1a99d65733f7` |
| `lib/runtime/dashboard/sections/management_actions.dart` | `lib/main.dart:9418-9975` | `a168bef4d11416e1977dc6bf8dac3ca7e352d1c3c62e3e9adf6193264c47ccf2` |
| `lib/runtime/dashboard/sections/room_cards.dart` | `lib/main.dart:9976-10748` | `4a1712361fb89520e058adc3dc9ff02140df743c48cf6a94d2854f4cd35df67e` |
| `lib/runtime/dashboard/sections/community_cards.dart` | `lib/main.dart:10749-11215` | `da496025db2e8415e258cc6f1c4aaab17612f992b2cfdd7c26d7498d1345a917` |
| `lib/runtime/dashboard/sections/dashboard_visuals.dart` | `lib/main.dart:11216-11585` | `6bfa10dd3df17192b024c4657d0476b616f9c95f8d4603e040de4647b83af334` |
| `lib/runtime/dashboard/sections/dashboard_controls.dart` | `lib/main.dart:11586-12281` | `8571745a945c9c0d39ff030fe18fddb6833bef5777bf4ef14644c9266eaec78d` |
| `lib/runtime/shared/widgets/dashboard_primitives.dart` | `lib/main.dart:12284-12497` | `19628a9c65a37ec3db936d2829a6a8c9ebe04efef1cc8ef2355635e544a1e408` |

`lib/runtime/dashboard/unispace_dashboard.dart` contains the original dashboard widget definition, original state fields, and a cross-section contract used only to divide the original state methods into focused files.
