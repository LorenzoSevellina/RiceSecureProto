import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'models.dart';
import 'sample_data.dart';
import 'screens/facilities_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/manager_bookings_screen.dart';
import 'theme.dart';

void main() => runApp(const RiceSecureApp());

class RiceSecureApp extends StatefulWidget {
  const RiceSecureApp({super.key});

  @override
  State<RiceSecureApp> createState() => _RiceSecureAppState();
}

class _RiceSecureAppState extends State<RiceSecureApp> {
  late final ThemeData _theme = buildAppTheme();

  UserRole? _role;
  String _userLabel = '';
  int _tabIndex = 0;
  bool _rainAlertActive = false;

  /// Facility chosen with "Reserve slot"; pre-selects it on the booking form.
  Facility? _reserveTarget;
  int _nextBookingNumber = 104;

  // Sample data only: held in memory, reset on restart.
  final List<Facility> facilities = buildSampleFacilities();
  final List<Booking> bookings = buildSampleBookings();

  void _login(UserRole role, String name) {
    setState(() {
      _role = role;
      _userLabel = name.trim().isEmpty
          ? (role == UserRole.farmer ? 'Mang Pedro' : 'Facility Operator')
          : name.trim();
      _tabIndex = 0;
      _reserveTarget = null;
    });
  }

  void _logout() {
    setState(() {
      _role = null;
      _rainAlertActive = false;
    });
  }

  void _toggleRain() => setState(() => _rainAlertActive = !_rainAlertActive);

  void _addFacility(Facility f) => setState(() => facilities.add(f));

  void _adjustSacks(Facility f, int delta) {
    setState(() {
      final next = f.availableSacks + delta;
      f.availableSacks = next < 0 ? 0 : next;
      if (f.availableSacks > f.capacity) f.capacity = f.availableSacks;
    });
  }

  void _togglePriority(Facility f) => setState(() => f.priorityListed = !f.priorityListed);

  Booking? _createBooking(String farmer, Facility f, int sacks) {
    if (sacks <= 0 || sacks > f.availableSacks) return null;
    final booking = Booking(
      code: 'RS-${_nextBookingNumber++}',
      farmerName: farmer.trim().isEmpty ? 'Local Farmer' : farmer.trim(),
      facilityName: f.name,
      sacks: sacks,
      feePaid: calculateFee(f, sacks),
      dropOff: 'Within 24 hours',
    );
    setState(() {
      f.availableSacks -= sacks;
      bookings.insert(0, booking);
    });
    return booking;
  }

  void _advanceStatus(Booking b) {
    setState(() {
      if (b.status == kPending) {
        b.status = kConfirmed;
      } else if (b.status == kConfirmed) {
        b.status = kCompleted;
      }
    });
  }

  void _rateBooking(Booking b, int stars) => setState(() => b.rating = stars);

  void _cancelBooking(Booking b) {
    setState(() {
      bookings.remove(b);
      for (final f in facilities) {
        if (f.name == b.facilityName) {
          f.availableSacks = math.min(f.capacity, f.availableSacks + b.sacks);
        }
      }
    });
  }

  Widget _buildShell(UserRole role) {
    final isOwner = role == UserRole.facilityOwner;
    final pendingCount = bookings.where((b) => b.status == kPending).length;

    final pages = <Widget>[
      HomeScreen(
        role: role,
        userLabel: _userLabel,
        rainAlertActive: _rainAlertActive,
        facilities: facilities,
        bookings: bookings,
        onToggleRain: _toggleRain,
        onLogout: _logout,
        onOpenFacilities: () => setState(() {
          _reserveTarget = null;
          _tabIndex = 1;
        }),
        onOpenBookings: () => setState(() {
          _reserveTarget = null;
          _tabIndex = 2;
        }),
      ),
      FacilitiesScreen(
        isOwner: isOwner,
        facilities: facilities,
        onAddFacility: _addFacility,
        onAdjustSacks: _adjustSacks,
        onTogglePriority: _togglePriority,
        onQuickReserve: (f) => setState(() {
          _reserveTarget = f;
          _tabIndex = 2;
        }),
      ),
      ManagerBookingsScreen(
        isOwner: isOwner,
        defaultFarmerName: role == UserRole.farmer ? _userLabel : 'Aling Rosa',
        facilities: facilities,
        bookings: bookings,
        preselected: _reserveTarget,
        onCreateBooking: _createBooking,
        onAdvanceStatus: _advanceStatus,
        onRateBooking: _rateBooking,
        onCancelBooking: _cancelBooking,
      ),
    ];

    return Scaffold(
      key: const ValueKey('shell'),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        child: KeyedSubtree(key: ValueKey<int>(_tabIndex), child: pages[_tabIndex]),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: (i) => setState(() {
            _reserveTarget = null;
            _tabIndex = i;
          }),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.warehouse_outlined),
              selectedIcon: Icon(Icons.warehouse_rounded),
              label: 'Facilities',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: isOwner && pendingCount > 0,
                label: Text('$pendingCount'),
                backgroundColor: AppColors.gold,
                textColor: AppColors.ink,
                child: const Icon(Icons.calendar_month_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: isOwner && pendingCount > 0,
                label: Text('$pendingCount'),
                backgroundColor: AppColors.gold,
                textColor: AppColors.ink,
                child: const Icon(Icons.calendar_month_rounded),
              ),
              label: isOwner ? 'Manager' : 'Bookings',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = _role;
    return MaterialApp(
      title: 'Rice-Secure',
      debugShowCheckedModeBanner: false,
      theme: _theme,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        child: role == null
            ? LoginScreen(key: const ValueKey('login'), onLogin: _login)
            : _buildShell(role),
      ),
    );
  }
}
