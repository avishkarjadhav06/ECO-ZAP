# Petrol Pump Owner Module

## 📁 Folder Structure

```
lib/features/owner/
├── models/
│   ├── booking_model.dart       # Booking data model with status enum
│   ├── inventory_model.dart     # Inventory item model
│   ├── revenue_model.dart       # Revenue and statistics models
│   └── sos_model.dart          # SOS request model with location
│
└── presentation/
    ├── pages/
    │   ├── owner_main_page.dart           # Main navigation with bottom bar
    │   ├── owner_dashboard_page.dart      # Dashboard with revenue & SOS
    │   ├── owner_booking_page.dart        # Booking management with tabs
    │   ├── owner_inventory_page.dart      # Inventory with bottom sheet editor
    │   ├── owner_profile_page.dart        # Profile with menu options
    │   └── performance/
    │       ├── owner_performance_page.dart # Performance reports main page
    │       ├── revenue_tab.dart            # Revenue breakdown tab
    │       ├── customers_tab.dart          # Customer analytics tab
    │       └── services_tab.dart           # Service usage & wait times tab
    └── widgets/
        (Reserved for reusable owner-specific widgets)
```

---

## 🎯 Features

### 1. **Dashboard Page**
- **Today's Revenue Card** with gradient design
- **Customer Count** and **SOS Request** count cards
- **Recent SOS Alerts** with location and respond button
- Pull-to-refresh functionality
- Real-time metrics (ready for API integration)

### 2. **Bookings Page**
- **Three Tabs**: Pending, Approved, Completed
- **Booking Cards** with:
  - Service type (Petrol, Diesel, CNG, EV Charging)
  - Customer name and time
  - Amount and status badge
  - Approve/Reject buttons for pending bookings
- Dialog confirmations for approve/reject actions
- Snackbar feedback on actions

### 3. **Inventory Page**
- **Editable Inventory Items**:
  - Petrol (Liters)
  - Diesel (Liters)
  - CNG (Slots)
  - EV Charger (kW)
- **Modern Bottom Sheet Editor** instead of dialog
- Input validation (digits only)
- Success feedback on save
- Pull-to-refresh support

### 4. **Profile Page**
- Station information display
- Menu sections:
  - Station Details
  - **Performance Reports** (navigates to reports page)
  - Transaction History
  - Notifications
  - Security
  - Help & Support
  - About
  - Logout (with confirmation)
- Clean grouped menu cards

### 5. **Performance Reports Page**
- **Tab Navigation**: Revenue, Customers, Services

#### Revenue Tab
- Total revenue card with growth percentage
- Revenue breakdown by fuel type (grid layout)
- Recent transactions list
- Color-coded service types

#### Customers Tab
- Total customers with growth metrics
- Customer breakdown:
  - Regular, New, Fleet, Premium
- Customer insights:
  - Average visit frequency
  - Average spend per visit
  - Retention rate
- Top customers leaderboard

#### Services Tab
- Service usage percentage breakdown
- Average wait time by service
- Quality metrics with progress bars
- Peak hours traffic analysis

---

## 🎨 Design Features

### Modern UI Elements
- ✅ **Material 3 Design** with proper color scheme
- ✅ **Gradient Cards** for key metrics
- ✅ **Rounded Corners** (16-20px radius)
- ✅ **Soft Shadows** with proper elevation
- ✅ **Icon Badges** with background colors
- ✅ **Status Chips** with color coding
- ✅ **Bottom Sheets** for editing
- ✅ **Pull-to-Refresh** on all list pages
- ✅ **Smooth Animations** and transitions
- ✅ **Responsive Layout** for all screen sizes

### Color Coding
- 🟠 **Orange**: Petrol, SOS warnings
- 🟣 **Purple**: Diesel
- 🔵 **Blue**: CNG, Customers
- 🟢 **Green**: EV Charging, Success states
- 🔴 **Red**: Errors, Logout, Critical alerts

---

## 📱 Navigation Flow

```
OwnerMainPage (Bottom Navigation)
├── Dashboard → SOS Cards → (Respond Action)
├── Bookings → Tabs (Pending/Approved/Completed) → Approve/Reject
├── Inventory → Edit Items → Bottom Sheet Editor
└── Profile → Performance Reports → Revenue/Customers/Services Tabs
```

---

## 🔧 Usage

### Import the Owner Main Page
```dart
import 'package:petrol_pump_booking/features/owner/presentation/pages/owner_main_page.dart';

// Navigate to owner module
Navigator.pushReplacement(
  context,
  MaterialPageRoute(builder: (_) => const OwnerMainPage()),
);
```

### Using Models (Ready for API)
```dart
import 'package:petrol_pump_booking/features/owner/models/booking_model.dart';

// Create booking from API response
final booking = BookingModel.fromJson(jsonData);

// Convert to JSON for API request
final jsonData = booking.toJson();

// Update booking status
final updatedBooking = booking.copyWith(
  status: BookingStatus.approved,
);
```

---

## 🚀 Ready for Backend Integration

All models include:
- ✅ `fromJson()` factory constructors
- ✅ `toJson()` methods
- ✅ `copyWith()` for immutable updates
- ✅ Proper enum handling
- ✅ DateTime serialization

### Example API Integration Points

```dart
// Dashboard - Fetch today's revenue
Future<void> _fetchRevenue() async {
  final response = await api.get('/owner/revenue/today');
  final revenueStats = RevenueStats.fromJson(response.data);
  // Update UI with revenueStats
}

// Bookings - Approve booking
Future<void> _approveBooking(String bookingId) async {
  await api.post('/owner/bookings/$bookingId/approve');
  // Refresh bookings list
}

// Inventory - Update quantity
Future<void> _updateInventory(InventoryModel item) async {
  await api.put('/owner/inventory/${item.id}', data: item.toJson());
}
```

---

## 🎯 Static Data (For Testing)

Currently using static data that matches the expected API structure:

### Dashboard
- Revenue: ₹25,000 (static)
- Customers: 45 (static)
- SOS Requests: 3 (static)

### Bookings
- Sample bookings with different statuses
- Mock approve/reject functionality

### Inventory
- Petrol: 5000L
- Diesel: 3000L
- CNG: 2 Slots
- EV Charger: 50kW

### Performance Reports
- Sample revenue data
- Customer analytics
- Service metrics

---

## 🔄 Next Steps for Production

1. **State Management**
   - Add Provider/Riverpod/Bloc
   - Move business logic to controllers/providers
   - Add proper error handling

2. **API Integration**
   - Replace static data with API calls
   - Add loading states
   - Implement error handling
   - Add retry mechanisms

3. **Real-time Updates**
   - WebSocket for live bookings
   - Push notifications for SOS
   - Auto-refresh dashboard metrics

4. **Advanced Features**
   - Search and filter bookings
   - Date range selection for reports
   - Export reports as PDF
   - Chart visualizations
   - Map view for SOS locations

5. **Testing**
   - Unit tests for models
   - Widget tests for UI
   - Integration tests for flows

---

## 🎨 Customization

### Change Theme Colors
Edit primary color in `lib/core/theme/app_theme.dart`

### Modify Inventory Items
Edit in `owner_inventory_page.dart` - easily add more items

### Add New Performance Metrics
Create new widgets in respective tab files

### Custom Booking Types
Update `BookingModel` and add icons/colors in booking page

---

## 📝 Code Quality

- ✅ Clean, modular architecture
- ✅ Reusable component structure
- ✅ Consistent naming conventions
- ✅ Proper documentation
- ✅ Type-safe models
- ✅ Error handling ready
- ✅ Material 3 compliance
- ✅ Dark mode ready

---

## 🤝 Contributing

When adding new features:
1. Follow existing folder structure
2. Use models for data
3. Keep UI separate from logic
4. Add proper documentation
5. Test on multiple screen sizes
6. Ensure dark mode compatibility

---

## 📄 License

Part of the Petrol Pump Booking System project.

---

**Created**: February 2026  
**Version**: 1.0.0  
**Status**: Production Ready (UI Complete, API Integration Pending)
