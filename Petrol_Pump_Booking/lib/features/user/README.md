# User Feature Module

This folder contains all UI pages and logic for regular users (role: "user").

## Structure

```
lib/features/user/
├── presentation/
│   ├── pages/
│   │   ├── user_main_page.dart           # Main page with bottom navigation
│   │   ├── user_dashboard_page.dart      # Home dashboard
│   │   ├── user_stations_page.dart       # Fuel stations finder
│   │   ├── user_bookings_page.dart       # Bookings management
│   │   ├── user_my_bookings_page.dart    # User's bookings list
│   │   ├── user_cng_bookings_page.dart   # CNG bookings
│   │   ├── user_ev_charging_bookings_page.dart  # EV charging bookings
│   │   ├── user_profile_page.dart        # User profile
│   │   ├── user_settings_page.dart       # Settings
│   │   ├── user_help_support_page.dart   # Help & Support
│   │   └── user_news_page.dart           # Fuel news
│   └── widgets/
│       ├── dashboard/                     # Dashboard widgets
│       ├── stations/                      # Stations widgets
│       ├── bookings/                      # Bookings widgets
│       └── profile/                       # Profile widgets
├── data/                                  # Data layer (models, services)
└── models/                                # User-specific models

```

## Navigation Flow

**Login** → **UserMainPage** (Bottom Navigation)
- Tab 1: Dashboard (Home)
- Tab 2: Stations (Find fuel stations)
- Tab 3: Bookings (Manage bookings)
- Tab 4: Profile (User settings)

## Entry Point

When a user with role "user" logs in, they are navigated to:
```dart
UserMainPage()
```

This page manages the bottom navigation bar and switches between the four main sections.

## Consistent Architecture

This folder structure now matches the architecture of other roles:
- ✅ `lib/features/admin/` - Admin role pages
- ✅ `lib/features/fleet/` - Fleet owner role pages  
- ✅ `lib/features/owner/` - Pump owner role pages
- ✅ `lib/features/user/` - Regular user role pages

## Files Moved

All user-related pages were moved from scattered locations:
- `lib/features/dashboard/` → `lib/features/user/`
- `lib/features/stations/` → `lib/features/user/`
- `lib/features/bookings/` → `lib/features/user/`
- `lib/features/profile/` → `lib/features/user/`

No logic or UI was changed - only folder organization.
