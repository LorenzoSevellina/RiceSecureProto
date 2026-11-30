import 'package:flutter/material.dart';

import 'theme.dart';

enum UserRole { farmer, facilityOwner }

const String kPending = 'Pending';
const String kConfirmed = 'Confirmed';
const String kCompleted = 'Completed';

class Facility {
  final String id;
  final String name;
  final String type; // Cooperative, Private, DA 2026
  final String location;
  final double distanceKm;
  final List<String> amenities;
  int capacity;
  int availableSacks;
  double ratePerSack;
  double rating;
  bool priorityListed;

  Facility({
    required this.id,
    required this.name,
    required this.type,
    required this.distanceKm,
    required this.availableSacks,
    required this.ratePerSack,
    int? capacity,
    this.location = 'Nueva Ecija',
    this.amenities = const [],
    this.rating = 4.8,
    this.priorityListed = false,
  }) : capacity = capacity ?? availableSacks;
}

class Booking {
  final String code;
  final String farmerName;
  final String facilityName;
  final int sacks;
  final double feePaid;
  final String dropOff;
  String status; // Pending, Confirmed, Completed
  int? rating;

  Booking({
    required this.code,
    required this.farmerName,
    required this.facilityName,
    required this.sacks,
    required this.feePaid,
    this.dropOff = 'Within 24 hours',
    this.status = kPending,
    this.rating,
  });
}

/// Service fee shown to the farmer (prototype pricing rules).
double calculateFee(Facility f, int sacks) {
  if (f.type == 'Cooperative') return 0.0;
  if (f.type == 'Private') return sacks * f.ratePerSack * 0.04;
  return sacks * 1.50;
}

String feeNote(Facility f) {
  if (f.type == 'Cooperative') return 'No service fee';
  if (f.type == 'Private') return '4% service fee';
  return 'Service fee ₱1.50 / sack';
}

/// Visual identity for each facility category.
class FacilityTypeMeta {
  final String label;
  final IconData icon;
  final Color tint;
  final Color ink;
  const FacilityTypeMeta(this.label, this.icon, this.tint, this.ink);
}

FacilityTypeMeta typeMeta(String type) {
  switch (type) {
    case 'Cooperative':
      return const FacilityTypeMeta(
        'Cooperative',
        Icons.groups_rounded,
        AppColors.sage,
        AppColors.leaf,
      );
    case 'Private':
      return const FacilityTypeMeta(
        'Private mill',
        Icons.factory_rounded,
        AppColors.goldSoft,
        AppColors.goldDeep,
      );
    default:
      return const FacilityTypeMeta(
        'DA 2026',
        Icons.account_balance_rounded,
        AppColors.govSoft,
        AppColors.govBlue,
      );
  }
}

String groupDigits(int n) {
  return n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
}

String peso(num value, {int decimals = 2}) {
  final fixed = value.toStringAsFixed(decimals);
  final parts = fixed.split('.');
  final whole = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
  return decimals > 0 ? '₱$whole.${parts[1]}' : '₱$whole';
}
