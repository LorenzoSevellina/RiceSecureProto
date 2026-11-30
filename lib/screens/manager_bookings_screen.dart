import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ManagerBookingsScreen extends StatefulWidget {
  final bool isOwner;
  final String defaultFarmerName;
  final List<Facility> facilities;
  final List<Booking> bookings;

  /// Facility chosen via "Reserve slot" on the facilities tab, if any.
  final Facility? preselected;

  /// Returns the created booking, or null if it could not be created.
  final Booking? Function(String farmer, Facility f, int sacks) onCreateBooking;
  final void Function(Booking b) onAdvanceStatus;
  final void Function(Booking b, int stars) onRateBooking;
  final void Function(Booking b) onCancelBooking;

  const ManagerBookingsScreen({
    super.key,
    required this.isOwner,
    required this.defaultFarmerName,
    required this.facilities,
    required this.bookings,
    required this.onCreateBooking,
    required this.onAdvanceStatus,
    required this.onRateBooking,
    required this.onCancelBooking,
    this.preselected,
  });

  @override
  State<ManagerBookingsScreen> createState() => _ManagerBookingsScreenState();
}

class _ManagerBookingsScreenState extends State<ManagerBookingsScreen> {
  late final TextEditingController _farmerCtrl = TextEditingController(text: widget.defaultFarmerName);
  final _sacksCtrl = TextEditingController(text: '30');
  late Facility _selected = widget.preselected ?? widget.facilities.first;
  bool _showCompleted = false;

  @override
  void dispose() {
    _farmerCtrl.dispose();
    _sacksCtrl.dispose();
    super.dispose();
  }

  int get _sacks => int.tryParse(_sacksCtrl.text) ?? 0;

  void _setSacks(int value) {
    setState(() => _sacksCtrl.text = value.toString());
  }

  void _bump(int delta) {
    final cap = _selected.availableSacks < 1 ? 1 : _selected.availableSacks;
    var next = _sacks + delta;
    if (next < 1) next = 1;
    if (next > cap) next = cap;
    _setSacks(next);
  }

  Future<void> _pickFacility() async {
    final chosen = await showModalBottomSheet<Facility>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FacilityPicker(facilities: widget.facilities, selected: _selected),
    );
    if (chosen != null) setState(() => _selected = chosen);
  }

  void _reserve() {
    final sacks = _sacks;
    if (sacks <= 0 || sacks > _selected.availableSacks) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid sack count within open capacity.')),
      );
      return;
    }
    final booking = widget.onCreateBooking(_farmerCtrl.text, _selected, sacks);
    if (booking == null) return;
    setState(() => _showCompleted = false);
    _showPass(booking);
  }

  void _showPass(Booking b) {
    showDialog<void>(context: context, builder: (_) => _PassDialog(booking: b));
  }

  Future<void> _confirmCancel(Booking b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Cancel this booking?', style: serif(24)),
        content: Text(
          'The ${b.sacks} reserved sacks will be released back to ${b.facilityName}.',
          style: sans(14, color: AppColors.muted, height: 1.4),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep booking')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 44),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    widget.onCancelBooking(b);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${b.code} cancelled · sacks restored')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.facilities.contains(_selected) && widget.facilities.isNotEmpty) {
      _selected = widget.facilities.first;
    }

    final active = widget.bookings.where((b) => b.status != kCompleted).toList();
    final completed = widget.bookings.where((b) => b.status == kCompleted).toList();
    final shown = _showCompleted ? completed : active;
    final owner = widget.isOwner;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            Reveal(
              child: ScreenHeader(
                eyebrow: owner ? 'Operations' : 'Reservations',
                title: owner ? 'Booking manager' : 'My bookings',
                subtitle: owner
                    ? 'Confirm arrivals and close out completed drying jobs.'
                    : 'Reserve a slot, then show your QR pass at drop-off.',
              ),
            ),
            if (!owner) ...[
              Reveal(index: 1, child: _buildReserveCard()),
              const SizedBox(height: 26),
            ],
            Reveal(
              index: 2,
              child: _SegmentToggle(
                leftLabel: owner ? 'Queue · ${active.length}' : 'Active · ${active.length}',
                rightLabel: 'Completed · ${completed.length}',
                showRight: _showCompleted,
                onChanged: (v) => setState(() => _showCompleted = v),
              ),
            ),
            const SizedBox(height: 16),
            if (shown.isEmpty)
              EmptyState(
                icon: _showCompleted ? Icons.verified_rounded : Icons.event_available_rounded,
                title: _showCompleted ? 'No completed bookings yet' : 'No active bookings',
                message: _showCompleted
                    ? 'Finished drying jobs will be listed here.'
                    : (owner ? 'New farmer reservations will appear here.' : 'Reserve a slot above to get started.'),
              )
            else
              for (final b in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _BookingCard(
                    booking: b,
                    isOwner: owner,
                    onViewPass: () => _showPass(b),
                    onAdvance: () => widget.onAdvanceStatus(b),
                    onCancel: () => _confirmCancel(b),
                    onRate: (n) => widget.onRateBooking(b, n),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildReserveCard() {
    final sel = _selected;
    final sacks = _sacks;
    final fee = calculateFee(sel, sacks < 0 ? 0 : sacks);
    final overCap = sacks > sel.availableSacks;
    final canReserve = sacks > 0 && !overCap && sel.availableSacks > 0;
    final meta = typeMeta(sel.type);

    return SoftCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Reserve a slot', style: serif(26)),
          const SizedBox(height: 4),
          Text(
            'Book drying or storage space and get a QR pass instantly.',
            style: sans(13.5, color: AppColors.muted, height: 1.4),
          ),
          const SizedBox(height: 18),
          _FieldLabel('Facility'),
          const SizedBox(height: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _pickFacility,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(color: meta.tint, borderRadius: BorderRadius.circular(13)),
                    child: Icon(meta.icon, size: 21, color: meta.ink),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sel.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: sans(14.5, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${groupDigits(sel.availableSacks)} sacks open · ${peso(sel.ratePerSack, decimals: 0)} / sack',
                          style: sans(12.5, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.expand_more_rounded, color: AppColors.muted),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _FieldLabel('Number of sacks (50 kg each)'),
          const SizedBox(height: 8),
          Row(
            children: [
              _StepIcon(icon: Icons.remove_rounded, onTap: () => _bump(-5)),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _sacksCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textAlign: TextAlign.center,
                  style: serif(26, height: 1.0),
                  onChanged: (_) => setState(() {}),
                  decoration: fieldDecoration(null, hint: '0'),
                ),
              ),
              const SizedBox(width: 10),
              _StepIcon(icon: Icons.add_rounded, onTap: () => _bump(5)),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final n in const [20, 50, 100])
                ChoicePill(
                  label: '$n',
                  selected: sacks == n,
                  onTap: () => _setSacks(n),
                ),
            ],
          ),
          if (overCap || sel.availableSacks == 0)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                sel.availableSacks == 0
                    ? 'This facility is fully booked.'
                    : 'Only ${groupDigits(sel.availableSacks)} sacks are open here.',
                style: sans(12.5, weight: FontWeight.w700, color: AppColors.danger),
              ),
            ),
          const SizedBox(height: 16),
          _FieldLabel('Farmer name'),
          const SizedBox(height: 8),
          TextField(
            controller: _farmerCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: fieldDecoration(null, hint: 'Your name', icon: Icons.person_outline_rounded),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.sage,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                _EstimateRow('Service fee', peso(fee)),
                const SizedBox(height: 8),
                _EstimateRow('Facility rate', '${peso(sel.ratePerSack, decimals: 0)} / sack'),
                const SizedBox(height: 8),
                const _EstimateRow('Drying window', '24–48 hours'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: canReserve ? _reserve : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.qr_code_2_rounded, size: 20),
                  const SizedBox(width: 8),
                  const Text('Reserve & get QR pass'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small building blocks
// ---------------------------------------------------------------------------

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: sans(13, weight: FontWeight.w900, color: AppColors.forest, letterSpacing: 0.2));
  }
}

class _EstimateRow extends StatelessWidget {
  const _EstimateRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: sans(13.5, color: AppColors.forest))),
        Text(value, style: sans(14, weight: FontWeight.w900, color: AppColors.forest)),
      ],
    );
  }
}

class _StepIcon extends StatelessWidget {
  const _StepIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.forest,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Icon(icon, size: 20, color: AppColors.goldSoft),
        ),
      ),
    );
  }
}

class _SegmentToggle extends StatelessWidget {
  const _SegmentToggle({
    required this.leftLabel,
    required this.rightLabel,
    required this.showRight,
    required this.onChanged,
  });

  final String leftLabel;
  final String rightLabel;
  final bool showRight;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(String label, bool isRight) {
      final selected = showRight == isRight;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(isRight),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: selected ? AppColors.forest : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Center(
              child: Text(
                label,
                style: sans(
                  13.5,
                  weight: FontWeight.w700,
                  color: selected ? AppColors.paper : AppColors.muted,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(children: [seg(leftLabel, false), seg(rightLabel, true)]),
    );
  }
}

/// Pending → Confirmed → Completed progress.
class _StatusTrack extends StatelessWidget {
  const _StatusTrack(this.status);

  final String status;

  static const _steps = [kPending, kConfirmed, kCompleted];

  @override
  Widget build(BuildContext context) {
    final idx = _steps.indexOf(status);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _steps.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: i == 0
                          ? const SizedBox(height: 2)
                          : Container(height: 2, color: i <= idx ? AppColors.leaf : AppColors.line),
                    ),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i <= idx ? AppColors.leaf : AppColors.card,
                        border: Border.all(color: i <= idx ? AppColors.leaf : AppColors.line, width: 1.6),
                      ),
                      child: i <= idx
                          ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
                          : null,
                    ),
                    Expanded(
                      child: i == _steps.length - 1
                          ? const SizedBox(height: 2)
                          : Container(height: 2, color: i < idx ? AppColors.leaf : AppColors.line),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _steps[i],
                  style: sans(
                    11.5,
                    weight: i == idx ? FontWeight.w900 : FontWeight.w700,
                    color: i <= idx ? AppColors.forest : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StarRating extends StatelessWidget {
  const _StarRating({required this.value, this.onChanged});

  final int value;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onChanged == null ? null : () => onChanged!(i),
            child: Padding(
              padding: const EdgeInsets.only(right: 2),
              child: Icon(
                i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
                size: onChanged == null ? 20 : 28,
                color: i <= value ? AppColors.gold : AppColors.line,
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Booking card
// ---------------------------------------------------------------------------

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.isOwner,
    required this.onViewPass,
    required this.onAdvance,
    required this.onCancel,
    required this.onRate,
  });

  final Booking booking;
  final bool isOwner;
  final VoidCallback onViewPass;
  final VoidCallback onAdvance;
  final VoidCallback onCancel;
  final ValueChanged<int> onRate;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final done = b.status == kCompleted;

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                b.code,
                style: sans(12, weight: FontWeight.w900, color: AppColors.goldDeep, letterSpacing: 1.4),
              ),
              const Spacer(),
              StatusPill(b.status),
            ],
          ),
          const SizedBox(height: 10),
          Text(isOwner ? b.farmerName : b.facilityName, style: serif(22, height: 1.15)),
          const SizedBox(height: 3),
          Text(
            isOwner ? b.facilityName : 'Booked by ${b.farmerName}',
            style: sans(13, color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.mist,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Info(label: 'Sacks', value: '${b.sacks}'),
                _Info(label: 'Service fee', value: peso(b.feePaid)),
                _Info(label: 'Drop-off', value: b.dropOff),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _StatusTrack(b.status),
          const SizedBox(height: 16),
          if (done) ...[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isOwner ? 'Farmer rating' : (b.rating == null ? 'Rate this facility' : 'Your rating'),
                        style: sans(12.5, weight: FontWeight.w700, color: AppColors.muted),
                      ),
                      const SizedBox(height: 4),
                      _StarRating(value: b.rating ?? 0, onChanged: isOwner ? null : onRate),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: onViewPass,
                  icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                  label: const Text('View pass'),
                ),
              ],
            ),
          ] else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10)),
                    onPressed: onViewPass,
                    icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                    label: const Text('View pass'),
                  ),
                ),
                if (isOwner) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      onPressed: onAdvance,
                      child: Text(b.status == kPending ? 'Confirm' : 'Complete'),
                    ),
                  ),
                ],
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Cancel & restore sacks',
                  onPressed: onCancel,
                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: sans(10.5, weight: FontWeight.w900, color: AppColors.muted, letterSpacing: 0.9),
          ),
          const SizedBox(height: 4),
          Text(value, style: sans(14, weight: FontWeight.w700, color: AppColors.forest, height: 1.25)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Facility picker + QR pass
// ---------------------------------------------------------------------------

class _FacilityPicker extends StatelessWidget {
  const _FacilityPicker({required this.facilities, required this.selected});

  final List<Facility> facilities;
  final Facility selected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: Text('Choose a facility', style: serif(26)),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                for (final f in facilities)
                  _PickerTile(
                    facility: f,
                    isSelected: identical(f, selected),
                    onTap: () => Navigator.pop(context, f),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({required this.facility, required this.isSelected, required this.onTap});

  final Facility facility;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = facility;
    final meta = typeMeta(f.type);
    final full = f.availableSacks == 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.sage : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? AppColors.leaf : AppColors.line,
              width: isSelected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: meta.tint, borderRadius: BorderRadius.circular(13)),
                child: Icon(meta.icon, size: 21, color: meta.ink),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.name, style: sans(14.5, weight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      full
                          ? 'Fully booked'
                          : '${groupDigits(f.availableSacks)} sacks open · ${peso(f.ratePerSack, decimals: 0)} / sack · ${f.distanceKm} km',
                      style: sans(12.5, color: full ? AppColors.danger : AppColors.muted),
                    ),
                  ],
                ),
              ),
              if (isSelected) const Icon(Icons.check_circle_rounded, color: AppColors.leaf),
            ],
          ),
        ),
      ),
    );
  }
}

class _PassDialog extends StatelessWidget {
  const _PassDialog({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: ColoredBox(
          color: AppColors.card,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.forest, AppColors.leaf],
                    ),
                  ),
                  child: Stack(
                    children: [
                      const GrainLayer(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const LogoMark(size: 26),
                                const SizedBox(width: 10),
                                Text(
                                  'DIGITAL PASS',
                                  style: sans(
                                    11,
                                    weight: FontWeight.w900,
                                    color: AppColors.goldSoft,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(b.code, style: serif(40, color: AppColors.paper, height: 1.0)),
                            const SizedBox(height: 6),
                            Text(
                              b.facilityName,
                              style: sans(14, color: AppColors.paper.withValues(alpha: 0.85)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // QR
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: SizedBox(
                          width: 168,
                          height: 168,
                          child: CustomPaint(painter: QrPainter(b.code)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Show this code at drop-off',
                        style: sans(13, weight: FontWeight.w700, color: AppColors.muted),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Prototype pass · not scannable',
                        style: sans(11.5, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: DashedDivider(),
                ),
                // Details
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 6),
                  child: Column(
                    children: [
                      _PassRow('Farmer', b.farmerName),
                      _PassRow('Volume', '${b.sacks} sacks'),
                      _PassRow('Service fee', peso(b.feePaid)),
                      _PassRow('Drop-off', b.dropOff),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(child: Text('Status', style: sans(13.5, color: AppColors.muted))),
                            StatusPill(b.status),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Done'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PassRow extends StatelessWidget {
  const _PassRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: sans(13.5, color: AppColors.muted)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: sans(14, weight: FontWeight.w700, color: AppColors.forest),
            ),
          ),
        ],
      ),
    );
  }
}
