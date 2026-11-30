import 'models.dart';

// PROTOTYPE ONLY: everything here is made-up sample data. There is no
// database or network call anywhere in the app; state lives in memory and
// resets whenever the app restarts.

List<Facility> buildSampleFacilities() {
  return [
    Facility(
      id: 'F1',
      name: 'Central Luzon Multi-Purpose Coop',
      type: 'Cooperative',
      location: 'Brgy. San Isidro, Cabanatuan City',
      distanceKm: 1.2,
      capacity: 200,
      availableSacks: 120,
      ratePerSack: 25,
      rating: 4.8,
      priorityListed: true,
      amenities: const ['Recirculating dryer', 'Covered floor'],
    ),
    Facility(
      id: 'F2',
      name: 'DA 2026 Warehouse A',
      type: 'DA 2026',
      location: 'Brgy. Bantug, Science City of Muñoz',
      distanceKm: 2.8,
      capacity: 800,
      availableSacks: 500,
      ratePerSack: 30,
      rating: 4.9,
      amenities: const ['900 m² warehouse', 'Moisture meter'],
    ),
    Facility(
      id: 'F3',
      name: 'Luzon Mill & Dryer',
      type: 'Private',
      location: 'Brgy. Maligaya, Talavera',
      distanceKm: 3.5,
      capacity: 300,
      availableSacks: 180,
      ratePerSack: 65,
      rating: 4.6,
      priorityListed: true,
      amenities: const ['Mechanical dryer', 'On-site milling'],
    ),
    Facility(
      id: 'F4',
      name: 'Bantug Farmers Association Dryer',
      type: 'Cooperative',
      location: 'Brgy. Bantug, Guimba',
      distanceKm: 4.6,
      capacity: 150,
      availableSacks: 24,
      ratePerSack: 20,
      rating: 4.7,
      amenities: const ['Recirculating dryer'],
    ),
    Facility(
      id: 'F5',
      name: 'Golden Harvest Silo',
      type: 'Private',
      location: 'Brgy. Pinili, Guimba',
      distanceKm: 6.1,
      capacity: 600,
      availableSacks: 420,
      ratePerSack: 55,
      rating: 4.5,
      amenities: const ['Storage silo', '24/7 access'],
    ),
  ];
}

List<Booking> buildSampleBookings() {
  return [
    Booking(
      code: 'RS-103',
      farmerName: 'Mang Pedro',
      facilityName: 'DA 2026 Warehouse A',
      sacks: 80,
      feePaid: 120.00,
      dropOff: 'Tomorrow, 8:00 AM',
      status: kConfirmed,
    ),
    Booking(
      code: 'RS-101',
      farmerName: 'Mang Pedro',
      facilityName: 'Central Luzon Multi-Purpose Coop',
      sacks: 40,
      feePaid: 0,
      dropOff: 'Today, 4:00 PM',
      status: kPending,
    ),
    Booking(
      code: 'RS-100',
      farmerName: 'Aling Rosa',
      facilityName: 'Luzon Mill & Dryer',
      sacks: 55,
      feePaid: 143.00,
      dropOff: 'Nov 24, 9:00 AM',
      status: kCompleted,
      rating: 5,
    ),
    Booking(
      code: 'RS-099',
      farmerName: 'Mang Pedro',
      facilityName: 'Golden Harvest Silo',
      sacks: 100,
      feePaid: 220.00,
      dropOff: 'Nov 18, 7:30 AM',
      status: kCompleted,
      rating: 4,
    ),
  ];
}
