import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

// ---------------------------------------------------------------------------
// Sample weather (prototype only: no network request is made)
// ---------------------------------------------------------------------------

class _Hour {
  final String time;
  final IconData icon;
  final int temp;
  const _Hour(this.time, this.icon, this.temp);
}

class _Weather {
  final int temp;
  final String condition;
  final String range;
  final IconData icon;
  final String headline;
  final String message;
  final String metrics;
  final List<Color> gradient;
  final List<_Hour> hours;

  const _Weather({
    required this.temp,
    required this.condition,
    required this.range,
    required this.icon,
    required this.headline,
    required this.message,
    required this.metrics,
    required this.gradient,
    required this.hours,
  });
}

const _clearWeather = _Weather(
  temp: 31,
  condition: 'Partly cloudy',
  range: 'High 33° · Low 25°',
  icon: Icons.wb_sunny_rounded,
  headline: 'A good drying window',
  message: 'Skies stay mostly clear for the next 24–48 hours. Sun-dry, or reserve a dryer to be safe.',
  metrics: 'Humidity 68%  ·  Rain 20%  ·  Wind 12 km/h',
  gradient: [AppColors.forest, AppColors.leaf],
  hours: [
    _Hour('Now', Icons.wb_sunny_rounded, 31),
    _Hour('3 PM', Icons.wb_sunny_rounded, 32),
    _Hour('6 PM', Icons.cloud_rounded, 29),
    _Hour('9 PM', Icons.cloud_rounded, 27),
    _Hour('12 AM', Icons.cloud_rounded, 26),
  ],
);

const _stormWeather = _Weather(
  temp: 26,
  condition: 'Heavy rain expected',
  range: 'High 28° · Low 23°',
  icon: Icons.thunderstorm_rounded,
  headline: 'Storm alert: secure indoor drying',
  message: 'Heavy rain is forecast within the 24–48 hour drying window. Move your harvest under cover now.',
  metrics: 'Humidity 91%  ·  Rain 85%  ·  Wind 38 km/h',
  gradient: [AppColors.stormDeep, AppColors.storm],
  hours: [
    _Hour('Now', Icons.cloud_rounded, 26),
    _Hour('3 PM', Icons.thunderstorm_rounded, 25),
    _Hour('6 PM', Icons.thunderstorm_rounded, 25),
    _Hour('9 PM', Icons.water_drop_rounded, 24),
    _Hour('12 AM', Icons.water_drop_rounded, 24),
  ],
);

// ---------------------------------------------------------------------------

class HomeScreen extends StatelessWidget {
  final UserRole role;
  final String userLabel;
  final bool rainAlertActive;
  final List<Facility> facilities;
  final List<Booking> bookings;
  final VoidCallback onToggleRain;
  final VoidCallback onLogout;
  final VoidCallback onOpenFacilities;
  final VoidCallback onOpenBookings;

  const HomeScreen({
    super.key,
    required this.role,
    required this.userLabel,
    required this.rainAlertActive,
    required this.facilities,
    required this.bookings,
    required this.onToggleRain,
    required this.onLogout,
    required this.onOpenFacilities,
    required this.onOpenBookings,
  });

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Magandang umaga';
    if (h < 18) return 'Magandang hapon';
    return 'Magandang gabi';
  }

  @override
  Widget build(BuildContext context) {
    final isOwner = role == UserRole.facilityOwner;
    final openSacks = facilities.fold<int>(0, (s, f) => s + f.availableSacks);
    final pendingCount = bookings.where((b) => b.status == kPending).length;
    final completedCount = bookings.where((b) => b.status == kCompleted).length;
    final recent = bookings.take(3).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          children: [
            Reveal(
              child: Row(
                children: [
                  const LogoMark(size: 42, shield: AppColors.forest, grain: AppColors.goldSoft),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting(),
                          style: sans(13, weight: FontWeight.w700, color: AppColors.muted),
                        ),
                        Text(
                          userLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: serif(26, height: 1.1),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  RoundIconButton(
                    icon: Icons.logout_rounded,
                    tooltip: 'Switch account / role',
                    onTap: onLogout,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Pill(
                isOwner ? 'Facility owner' : 'Farmer',
                icon: isOwner ? Icons.warehouse_rounded : Icons.agriculture_rounded,
                background: AppColors.sage,
                foreground: AppColors.forest,
                dense: true,
              ),
            ),
            const SizedBox(height: 18),
            Reveal(
              index: 1,
              child: _WeatherHero(
                weather: rainAlertActive ? _stormWeather : _clearWeather,
                alert: rainAlertActive,
                isOwner: isOwner,
                onToggle: onToggleRain,
                onAction: onOpenFacilities,
              ),
            ),
            const SizedBox(height: 22),
            Reveal(
              index: 2,
              child: Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      value: openSacks,
                      label: 'Open sacks',
                      icon: Icons.inventory_2_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      value: pendingCount,
                      label: 'Pending',
                      icon: Icons.schedule_rounded,
                      tint: AppColors.goldSoft,
                      iconColor: AppColors.goldDeep,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      value: completedCount,
                      label: 'Completed',
                      icon: Icons.verified_rounded,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Reveal(
              index: 3,
              child: isOwner ? const _FeeSchedule() : const _SpoilageFact(),
            ),
            const SizedBox(height: 26),
            Reveal(
              index: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader('Quick actions'),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _ActionCard(
                            icon: Icons.warehouse_rounded,
                            title: isOwner ? 'Enlist & slots' : 'Browse facilities',
                            caption: isOwner ? 'Manage capacity' : 'Dryers near you',
                            onTap: onOpenFacilities,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ActionCard(
                            icon: Icons.qr_code_2_rounded,
                            title: isOwner ? 'Manage bookings' : 'Bookings & QR',
                            caption: isOwner ? 'Confirm arrivals' : 'Your passes',
                            onTap: onOpenBookings,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Reveal(
              index: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    'Recent activity',
                    trailing: TextButton(onPressed: onOpenBookings, child: const Text('See all')),
                  ),
                  const SizedBox(height: 8),
                  if (recent.isEmpty)
                    const SoftCard(
                      child: EmptyState(
                        icon: Icons.event_available_rounded,
                        title: 'Nothing yet',
                        message: 'Reservations will show up here.',
                      ),
                    )
                  else
                    SoftCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (var i = 0; i < recent.length; i++) ...[
                            if (i > 0) const Divider(indent: 16, endIndent: 16),
                            _ActivityRow(booking: recent[i], onTap: onOpenBookings),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _WeatherHero extends StatelessWidget {
  const _WeatherHero({
    required this.weather,
    required this.alert,
    required this.isOwner,
    required this.onToggle,
    required this.onAction,
  });

  final _Weather weather;
  final bool alert;
  final bool isOwner;
  final VoidCallback onToggle;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final w = weather;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: w.gradient,
        ),
        boxShadow: [
          BoxShadow(
            color: w.gradient.first.withValues(alpha: 0.32),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          const GrainLayer(),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Pill(
                      'Sample forecast · Nueva Ecija',
                      icon: Icons.place_rounded,
                      background: Colors.white.withValues(alpha: 0.14),
                      foreground: AppColors.paper,
                      dense: true,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${w.temp}°', style: serif(68, color: AppColors.paper, height: 0.95)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              w.condition,
                              style: sans(16, weight: FontWeight.w700, color: AppColors.paper),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              w.range,
                              style: sans(12.5, color: AppColors.paper.withValues(alpha: 0.75)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Icon(w.icon, size: 44, color: AppColors.goldSoft),
                  ],
                ),
                const SizedBox(height: 18),
                Text(w.headline, style: serif(24, color: AppColors.paper, height: 1.15)),
                const SizedBox(height: 8),
                Text(
                  w.message,
                  style: sans(14, color: AppColors.paper.withValues(alpha: 0.86), height: 1.45),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (final h in w.hours)
                        Column(
                          children: [
                            Text(
                              h.time,
                              style: sans(11.5, color: AppColors.paper.withValues(alpha: 0.75)),
                            ),
                            const SizedBox(height: 6),
                            Icon(h.icon, size: 20, color: AppColors.goldSoft),
                            const SizedBox(height: 6),
                            Text(
                              '${h.temp}°',
                              style: sans(13.5, weight: FontWeight.w700, color: AppColors.paper),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  w.metrics,
                  style: sans(12, color: AppColors.paper.withValues(alpha: 0.75), letterSpacing: 0.2),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    if (alert)
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.ink,
                          minimumSize: const Size(0, 46),
                        ),
                        onPressed: onAction,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(isOwner ? 'Review slot capacity' : 'Find a dryer now'),
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                      ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.paper,
                        minimumSize: const Size(0, 46),
                        side: BorderSide(color: AppColors.paper.withValues(alpha: 0.4)),
                      ),
                      onPressed: onToggle,
                      icon: Icon(
                        alert ? Icons.wb_sunny_rounded : Icons.thunderstorm_rounded,
                        size: 18,
                      ),
                      label: Text(alert ? 'Clear alert' : 'Simulate storm'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.icon,
    this.tint = AppColors.sage,
    this.iconColor = AppColors.leaf,
  });

  final int value;
  final String label;
  final IconData icon;
  final Color tint;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: CountUp(value: value, style: serif(34, height: 1.0)),
          ),
          const SizedBox(height: 4),
          Text(label, style: sans(12, weight: FontWeight.w700, color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _SpoilageFact extends StatelessWidget {
  const _SpoilageFact();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.goldSoft,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('15–17%', style: serif(38, color: AppColors.goldDeep, height: 1.0)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'of the yearly rice crop is lost to spoilage. Dry wet palay within 24–48 hours to protect grain quality and price.',
              style: sans(13, color: AppColors.ink, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeeSchedule extends StatelessWidget {
  const _FeeSchedule();

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String, String)>[
      ('Cooperative', 'Cooperative', '₱0 listing'),
      ('Private', 'Private mill', '3–5% commission or ₱1–₱2 per sack'),
      ('DA 2026', 'Priority placement', '₱1,000 per month'),
    ];
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fee schedule', style: serif(21)),
          const SizedBox(height: 14),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: i == 2 ? AppColors.goldSoft : typeMeta(rows[i].$1).tint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    i == 2 ? Icons.star_rounded : typeMeta(rows[i].$1).icon,
                    size: 19,
                    color: i == 2 ? AppColors.goldDeep : typeMeta(rows[i].$1).ink,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(rows[i].$2, style: sans(14, weight: FontWeight.w700)),
                      Text(rows[i].$3, style: sans(12.5, color: AppColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.caption,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onTap,
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.forest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 22, color: AppColors.goldSoft),
              ),
              const Spacer(),
              const Icon(Icons.arrow_forward_rounded, size: 18, color: AppColors.muted),
            ],
          ),
          const SizedBox(height: 16),
          Text(title, style: sans(15, weight: FontWeight.w900, color: AppColors.forest)),
          const SizedBox(height: 2),
          Text(caption, style: sans(12.5, color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.booking, required this.onTap});

  final Booking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final done = b.status == kCompleted;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: done ? AppColors.sage : AppColors.goldSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                done ? Icons.verified_rounded : Icons.schedule_rounded,
                size: 20,
                color: done ? AppColors.leaf : AppColors.goldDeep,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    b.facilityName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: sans(14, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${b.code} · ${b.sacks} sacks · ${b.farmerName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: sans(12.5, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusPill(b.status),
          ],
        ),
      ),
    );
  }
}
