import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class LoginScreen extends StatefulWidget {
  final void Function(UserRole role, String name) onLogin;

  const LoginScreen({super.key, required this.onLogin});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameCtrl = TextEditingController();
  UserRole _role = UserRole.farmer;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFarmer = _role == UserRole.farmer;

    return Scaffold(
      backgroundColor: AppColors.forest,
      body: Stack(
        children: [
          // Backdrop: deep green gradient, grain texture and a warm glow.
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0B2F22), AppColors.forest, Color(0xFF17543A)],
                ),
              ),
            ),
          ),
          const GrainLayer(color: Color(0x0FFFFFFF)),
          Positioned(
            top: -90,
            right: -70,
            child: IgnorePointer(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.gold.withValues(alpha: 0.35),
                      AppColors.gold.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Reveal(child: _Brand()),
                          ),
                        ),
                      ),
                      Reveal(index: 2, child: _buildPanel(isFarmer)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanel(bool isFarmer) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        24,
        28,
        24,
        24 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Welcome back', style: serif(30)),
          const SizedBox(height: 6),
          Text(
            'Choose your portal to continue.',
            style: sans(14, color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _RoleTile(
                  icon: Icons.agriculture_rounded,
                  title: 'Farmer',
                  caption: 'Book dryers and storage',
                  selected: isFarmer,
                  onTap: () => setState(() => _role = UserRole.farmer),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _RoleTile(
                  icon: Icons.warehouse_rounded,
                  title: 'Facility Owner',
                  caption: 'List capacity, manage slots',
                  selected: !isFarmer,
                  onTap: () => setState(() => _role = UserRole.facilityOwner),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameCtrl,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.words,
            decoration: fieldDecoration(
              isFarmer ? 'Your name (optional)' : 'Cooperative / mill name (optional)',
              icon: Icons.person_outline_rounded,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => widget.onLogin(_role, _nameCtrl.text),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Continue as ${isFarmer ? 'Farmer' : 'Facility Owner'}'),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              'Prototype · sample data only',
              style: sans(12, color: AppColors.muted, letterSpacing: 0.3),
            ),
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LogoMark(size: 64),
        const SizedBox(height: 22),
        Text('Rice-Secure', style: serif(46, color: AppColors.paper, height: 1.0)),
        const SizedBox(height: 12),
        Text(
          'Every grain, safe from the storm.',
          style: sans(16, color: AppColors.goldSoft, height: 1.4),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _brandChip(Icons.thunderstorm_rounded, 'Weather alerts'),
            _brandChip(Icons.warehouse_rounded, 'Dryers & silos'),
            _brandChip(Icons.qr_code_2_rounded, 'QR passes'),
          ],
        ),
      ],
    );
  }

  Widget _brandChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.goldSoft),
          const SizedBox(width: 6),
          Text(label, style: sans(12, weight: FontWeight.w700, color: AppColors.paper)),
        ],
      ),
    );
  }
}

class _RoleTile extends StatelessWidget {
  const _RoleTile({
    required this.icon,
    required this.title,
    required this.caption,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String caption;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? AppColors.sage : AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.leaf : AppColors.line,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.forest : AppColors.mist,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      size: 20,
                      color: selected ? AppColors.goldSoft : AppColors.forest,
                    ),
                  ),
                  const Spacer(),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: selected ? 1 : 0,
                    child: const Icon(Icons.check_circle_rounded, size: 20, color: AppColors.leaf),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(title, style: sans(15, weight: FontWeight.w900, color: AppColors.forest)),
              const SizedBox(height: 2),
              Text(caption, style: sans(12, color: AppColors.muted, height: 1.3)),
            ],
          ),
        ),
      ),
    );
  }
}
