# Fleet Owner Module

Production-ready Flutter UI module for fleet owners managing multiple vehicles and bulk fuel bookings.

## Features

### 1. Bottom Navigation
- **Home**: Dashboard with fleet statistics
- **Vehicles**: List and manage fleet vehicles
- **Bookings**: Bulk booking management
- **Profile**: Company settings and account management

### 2. Fleet Dashboard (`fleet_dashboard_page.dart`)
- Welcome header with company info
- 4 statistical cards:
  - Total Vehicles
  - Active Bookings
  - Monthly Spend
  - Fuel Saved
- Clean grid layout with consistent styling

### 3. Fleet Vehicles (`fleet_vehicles_page.dart`)
- List of all fleet vehicles
- Vehicle details (name, fuel type, status)
- Status indicators (Active, Maintenance)
- Add new vehicle functionality (placeholder)
- Vehicle detail navigation (placeholder)

### 4. Fleet Bookings (`fleet_bookings_page.dart`)
- Bulk booking list view
- Booking details:
  - Title and type
  - Number of vehicles
  - Scheduled time
  - Total amount
  - Station location
- Action buttons (View Details, Modify)
- Add new booking functionality (placeholder)

### 5. Fleet Profile (`fleet_profile_page.dart`)
- Profile header with:
  - Company avatar
  - Username
  - Company name
  - Fleet size badge
- Menu options:
  - Company Details
  - Vehicle Management
  - Fleet Reports
  - Wallet & Payments
  - Help & Support
- Logout functionality with confirmation dialog

## Design System

### Centralized Color System
**All colors now use `OwnerColors` from `lib/core/constants/owner_colors.dart`**

#### Primary Colors
- Primary Green: `OwnerColors.primaryGreen` (0xFF2E7D32)
- Light Green: `OwnerColors.lightGreen` (0xFFE6F2E8)

#### Accent Colors
- Customer Blue: `OwnerColors.customerBlue`
- Success Green: `OwnerColors.successGreen`
- SOS Orange: `OwnerColors.sosOrange`
- Error Red: `OwnerColors.errorRed`

#### Background Colors
- Background White: `OwnerColors.backgroundWhite`
- Background Light: `OwnerColors.backgroundLight`

#### Text Colors
- Text Primary: `OwnerColors.textPrimary`
- Text Secondary: `OwnerColors.textSecondary`
- Text Light: `OwnerColors.textLight`
- Text White: `OwnerColors.textWhite`

#### Shadows
- Standard Shadow: `OwnerColors.standardShadow`
- Shadow Light: `OwnerColors.shadowLight`
- Shadow Medium: `OwnerColors.shadowMedium`

### Card Styling Constants
- Border Radius: `OwnerColors.cardBorderRadius` (18.0)
- Button Border Radius: `OwnerColors.buttonBorderRadius` (12.0)
- Small Border Radius: `OwnerColors.smallBorderRadius` (8.0)

### Spacing Constants
- Page Padding: `OwnerColors.pagePadding` (20.0)
- Card Padding: `OwnerColors.cardPadding` (20.0)
- Section Spacing: `OwnerColors.sectionSpacing` (16.0)
- Element Spacing: `OwnerColors.elementSpacing` (12.0)
- Small Spacing: `OwnerColors.smallSpacing` (8.0)

### Typography
- Page Title: 18px, bold, `OwnerColors.textPrimary`
- Card Title: 16px, w600, `OwnerColors.textPrimary`
- Card Value: 24px, bold, `OwnerColors.textPrimary`
- Labels: 13-14px, `OwnerColors.textSecondary`

## File Structure

```
lib/features/fleet/
├── presentation/
│   ├── pages/
│   │   ├── fleet_main_page.dart          # Bottom navigation container
│   │   ├── fleet_dashboard_page.dart     # Dashboard with stats
│   │   ├── fleet_vehicles_page.dart      # Vehicle list
│   │   ├── fleet_bookings_page.dart      # Bulk bookings
│   │   └── fleet_profile_page.dart       # Profile and settings
│   └── widgets/
│       └── fleet_stat_card.dart          # Reusable stat card
└── README.md
```

## Usage

### Navigation to Fleet Module
```dart
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const FleetMainPage()),
);
```

### Demo Data
All pages currently use static demo data. Ready for integration with:
- Firebase/Backend API
- State management (Provider, Bloc, Riverpod)
- Models and services

## TODO (Future Integration)
- [ ] Connect to backend API
- [ ] Add state management
- [ ] Implement actual logout logic
- [ ] Add vehicle details page
- [ ] Add booking creation flow
- [ ] Implement real-time updates
- [ ] Add filters and search
- [ ] Add pull-to-refresh
- [ ] Add pagination for large lists
- [ ] Implement wallet integration

## Dependencies
Standard Flutter dependencies (already in project):
- `flutter/material.dart`

## Notes
- Follows existing app architecture (owner/admin modules)
- Consistent with app theme and design system
- All analyzer warnings resolved
- Production-ready code with proper documentation
- Responsive to different screen sizes
