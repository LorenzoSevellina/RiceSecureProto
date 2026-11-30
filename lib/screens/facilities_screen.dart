import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class FacilitiesScreen extends StatefulWidget {
  final bool isOwner;
  final List<Facility> facilities;
  final void Function(Facility) onAddFacility;
  final void Function(Facility, int delta) onAdjustSacks;
  final void Function(Facility) onTogglePriority;
  final void Function(Facility) onQuickReserve;

  const FacilitiesScreen({
    super.key,
    required this.isOwner,
    required this.facilities,
    required this.onAddFacility,
    required this.onAdjustSacks,
    required this.onTogglePriority,
    required this.onQuickReserve,
  });

  @override
  State<FacilitiesScreen> createState() => _FacilitiesScreenState();
}

class _FacilitiesScreenState extends State<FacilitiesScreen> {
  static const _filters = ['All', 'Cooperative', 'Private', 'DA 2026'];

  String _filter = 'All';
  String _query = '';

  Future<void> _openEnlistSheet() async {
    final created = await showModalBottomSheet<Facility>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _EnlistSheet(),
    );
    if (created == null || !mounted) return;
    widget.onAddFacility(created);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${created.name} is now listed')),
    );
  }

  List<Facility> _visible() {
    final q = _query.trim().toLowerCase();
    final list = widget.facilities.where((f) {
      final matchesType = _filter == 'All' || f.type == _filter;
      final matchesQuery =
          q.isEmpty || f.name.toLowerCase().contains(q) || f.location.toLowerCase().contains(q);
      return matchesType && matchesQuery;
    }).toList();
    list.sort((a, b) {
      final byPriority = (b.priorityListed ? 1 : 0).compareTo(a.priorityListed ? 1 : 0);
      if (byPriority != 0) return byPriority;
      return a.distanceKm.compareTo(b.distanceKm);
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible();
    final owner = widget.isOwner;

    return Scaffold(
      floatingActionButton: owner
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.forest,
              foregroundColor: AppColors.paper,
              elevation: 2,
              shape: const StadiumBorder(),
              onPressed: _openEnlistSheet,
              icon: const Icon(Icons.add_business_rounded),
              label: Text('Enlist facility', style: sans(14, weight: FontWeight.w700, color: AppColors.paper)),
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
          children: [
            Reveal(
              child: ScreenHeader(
                eyebrow: owner ? 'Your network' : 'Near you',
                title: owner ? 'Enlisted facilities' : 'Nearby facilities',
                subtitle: owner
                    ? 'Keep open capacity up to date so farmers can book with confidence.'
                    : 'Reserve drying and storage space before the weather turns.',
              ),
            ),
            Reveal(
              index: 1,
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                textInputAction: TextInputAction.search,
                decoration: fieldDecoration(null, hint: 'Search by name or barangay', icon: Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 12),
            Reveal(
              index: 1,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final t in _filters)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoicePill(
                          label: t,
                          selected: _filter == t,
                          onTap: () => setState(() => _filter = t),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                visible.length == 1 ? '1 facility' : '${visible.length} facilities',
                style: sans(12.5, weight: FontWeight.w700, color: AppColors.muted, letterSpacing: 0.3),
              ),
            ),
            const SizedBox(height: 10),
            if (visible.isEmpty)
              const EmptyState(
                icon: Icons.search_rounded,
                title: 'No facilities found',
                message: 'Try a different category or search term.',
              )
            else
              for (var i = 0; i < visible.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Reveal(
                    index: i > 4 ? 4 : i,
                    child: _FacilityCard(
                      facility: visible[i],
                      isOwner: owner,
                      onReserve: () => widget.onQuickReserve(visible[i]),
                      onAdjust: (d) => widget.onAdjustSacks(visible[i], d),
                      onTogglePriority: () => widget.onTogglePriority(visible[i]),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _FacilityCard extends StatelessWidget {
  const _FacilityCard({
    required this.facility,
    required this.isOwner,
    required this.onReserve,
    required this.onAdjust,
    required this.onTogglePriority,
  });

  final Facility facility;
  final bool isOwner;
  final VoidCallback onReserve;
  final void Function(int delta) onAdjust;
  final VoidCallback onTogglePriority;

  @override
  Widget build(BuildContext context) {
    final f = facility;
    final meta = typeMeta(f.type);
    final ratio = f.capacity == 0 ? 0.0 : f.availableSacks / f.capacity;
    final barColor = ratio > 0.4
        ? AppColors.leaf
        : (ratio > 0.15 ? AppColors.gold : AppColors.danger);
    final soldOut = f.availableSacks == 0;

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: meta.tint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(meta.icon, color: meta.ink, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.name, style: serif(20, height: 1.15)),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(Icons.place_rounded, size: 14, color: AppColors.muted),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            f.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: sans(12.5, color: AppColors.muted),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (f.priorityListed)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Pill(
                    'Priority',
                    icon: Icons.star_rounded,
                    background: AppColors.goldSoft,
                    foreground: AppColors.goldDeep,
                    dense: true,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.near_me_rounded, size: 15, color: AppColors.leaf),
              const SizedBox(width: 5),
              Text('${f.distanceKm} km', style: sans(13, weight: FontWeight.w700)),
              const SizedBox(width: 14),
              const Icon(Icons.star_rounded, size: 16, color: AppColors.gold),
              const SizedBox(width: 4),
              Text(f.rating.toStringAsFixed(1), style: sans(13, weight: FontWeight.w700)),
              const SizedBox(width: 14),
              Pill(meta.label, background: meta.tint, foreground: meta.ink, dense: true),
            ],
          ),
          if (f.amenities.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final a in f.amenities) Tag(a)],
            ),
          ],
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: groupDigits(f.availableSacks), style: serif(32, height: 1.0)),
                      TextSpan(
                        text: '  of ${groupDigits(f.capacity)} sacks open',
                        style: sans(13, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    peso(f.ratePerSack, decimals: 0),
                    style: sans(19, weight: FontWeight.w900, color: AppColors.forest),
                  ),
                  Text('per sack', style: sans(11.5, color: AppColors.muted)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          CapacityBar(value: ratio, color: barColor),
          if (ratio <= 0.15)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                soldOut ? 'Fully booked' : 'Almost full',
                style: sans(12, weight: FontWeight.w900, color: AppColors.danger),
              ),
            ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 14),
          if (!isOwner)
            Row(
              children: [
                Expanded(
                  child: Text(
                    feeNote(f),
                    style: sans(12.5, weight: FontWeight.w700, color: AppColors.muted),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: soldOut ? null : onReserve,
                  child: Text(soldOut ? 'Fully booked' : 'Reserve slot'),
                ),
              ],
            )
          else
            Row(
              children: [
                _StepButton(label: '-25', onTap: () => onAdjust(-25)),
                const SizedBox(width: 8),
                _StepButton(label: '+25', onTap: () => onAdjust(25)),
                const Spacer(),
                _PriorityToggle(active: f.priorityListed, onTap: onTogglePriority),
              ],
            ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 44),
        padding: const EdgeInsets.symmetric(horizontal: 14),
      ),
      onPressed: onTap,
      child: Text(label),
    );
  }
}

class _PriorityToggle extends StatelessWidget {
  const _PriorityToggle({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: active,
      label: 'Priority placement',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: active ? AppColors.goldSoft : AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: active ? AppColors.gold : const Color(0xFFD3CBB3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                active ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 18,
                color: active ? AppColors.goldDeep : AppColors.muted,
              ),
              const SizedBox(width: 6),
              Text(
                'Priority',
                style: sans(
                  14,
                  weight: FontWeight.w700,
                  color: active ? AppColors.goldDeep : AppColors.forest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Enlist bottom sheet
// ---------------------------------------------------------------------------

class _EnlistSheet extends StatefulWidget {
  const _EnlistSheet();

  @override
  State<_EnlistSheet> createState() => _EnlistSheetState();
}

class _EnlistSheetState extends State<_EnlistSheet> {
  final _nameCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _distanceCtrl = TextEditingController(text: '2.0');
  final _sacksCtrl = TextEditingController(text: '200');
  final _rateCtrl = TextEditingController(text: '25');
  String _type = 'Cooperative';
  bool _priority = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    _distanceCtrl.dispose();
    _sacksCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  String get _typeHint {
    switch (_type) {
      case 'Cooperative':
        return 'Cooperatives list for ₱0.';
      case 'Private':
        return 'Private owners pay a 3–5% commission or ₱1–₱2 per sack.';
      default:
        return 'DA 2026 facilities are onboarded with the Department of Agriculture.';
    }
  }

  void _submit() {
    final dist = double.tryParse(_distanceCtrl.text) ?? 2.0;
    final sacks = int.tryParse(_sacksCtrl.text) ?? 100;
    Navigator.pop(
      context,
      Facility(
        id: 'F-${DateTime.now().millisecondsSinceEpoch}',
        name: _nameCtrl.text.trim().isEmpty ? 'Enlisted Dryer Hub' : _nameCtrl.text.trim(),
        type: _type,
        location: _locationCtrl.text.trim().isEmpty ? 'Nueva Ecija' : _locationCtrl.text.trim(),
        distanceKm: dist < 0 ? 0.0 : dist,
        availableSacks: sacks < 0 ? 0 : sacks,
        ratePerSack: double.tryParse(_rateCtrl.text) ?? 25,
        priorityListed: _priority,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Enlist a facility', style: serif(28)),
            const SizedBox(height: 4),
            Text(
              'List your dryer or warehouse so nearby farmers can book it.',
              style: sans(13.5, color: AppColors.muted, height: 1.4),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: fieldDecoration('Facility or co-op name', icon: Icons.warehouse_outlined),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _locationCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: fieldDecoration('Barangay / municipality', icon: Icons.place_outlined),
            ),
            const SizedBox(height: 18),
            Text('Category', style: sans(13, weight: FontWeight.w900, color: AppColors.forest)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in const ['Cooperative', 'Private', 'DA 2026'])
                  ChoicePill(
                    label: t,
                    selected: _type == t,
                    onTap: () => setState(() => _type = t),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(_typeHint, style: sans(12.5, color: AppColors.muted, height: 1.4)),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _distanceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: fieldDecoration('Km away'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _sacksCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: fieldDecoration('Sacks'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _rateCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: fieldDecoration('Rate ₱'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _priority = !_priority),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _priority ? AppColors.goldSoft : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _priority ? AppColors.gold : AppColors.line),
                ),
                child: Row(
                  children: [
                    Icon(
                      _priority ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: _priority ? AppColors.goldDeep : AppColors.muted,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Priority placement', style: sans(14, weight: FontWeight.w700)),
                          Text('₱1,000 per month · shown first to farmers',
                              style: sans(12.5, color: AppColors.muted)),
                        ],
                      ),
                    ),
                    Icon(
                      _priority ? Icons.check_circle_rounded : Icons.circle_outlined,
                      color: _priority ? AppColors.goldDeep : AppColors.line,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: _submit, child: const Text('Enlist facility')),
            ),
          ],
        ),
      ),
    );
  }
}
