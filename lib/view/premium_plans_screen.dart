import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_playback_music/view/app_shell.dart';

class PremiumPlansScreen extends StatefulWidget {
  const PremiumPlansScreen({super.key});

  @override
  State<PremiumPlansScreen> createState() => _PremiumPlansScreenState();
}

class _PremiumPlansScreenState extends State<PremiumPlansScreen> {
  int _step = 0;
  String _selectedPlan = 'Free';

  static const List<_PlanDetailsModel> _planDetails = [
    _PlanDetailsModel(
      name: 'Free',
      heading: 'Free have design to build? or small budget?',
      price: '?0',
      period: '/month',
      features: [
        'Listen with ads',
        'Limited skips',
        'Standard audio quality',
        'Online playback only',
      ],
      continueLabel: 'Continue with Free',
    ),
    _PlanDetailsModel(
      name: 'Basics',
      heading: 'Basics for everyday listening',
      price: '?49',
      period: '/month',
      features: [
        'Fewer ads',
        'More skips',
        'Better audio quality',
        'Online playback',
      ],
      continueLabel: 'Continue with Basics',
    ),
    _PlanDetailsModel(
      name: 'Premium',
      heading: 'Premium for full Playback freedom',
      price: '?99',
      period: '/month',
      features: [
        'Ad-free listening',
        'Unlimited skips',
        'High audio quality',
        'Offline playback',
      ],
      continueLabel: 'Continue with Premium',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF6FFE9), Color(0xFFE7FFC8), Color(0xFFD7F76B)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _TopBar(
                  title: _step == 0 ? 'Premium Plans' : 'Choose Plan',
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(height: 24),
                if (_step == 0) ..._buildIntroPage(),
                if (_step == 1) ..._buildPlanPage(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildIntroPage() {
    return [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: const Color(0xFFD6E1FF)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x184565F2),
              blurRadius: 24,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          children: [
            const Text(
              'Unlock Premium Music',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1D276E),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Enjoy ad-free listening, unlimited skips, and offline playback music.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF60709A),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: 128,
              height: 128,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF4565F2).withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFD6E1FF)),
              ),
              child: Image.asset(
                'assets/images/Play_back_3.png',
                width: 92,
                height: 92,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 30),
            _PrimaryButton(
              label: 'Next',
              onPressed: () => setState(() => _step = 1),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      _PlanDots(step: _step, total: 2),
    ];
  }

  List<Widget> _buildPlanPage() {
    final selected = _planDetails.firstWhere(
      (plan) => plan.name == _selectedPlan,
    );

    return [
      const Text(
        'Access Premium Features on Every Plan',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 27,
          fontWeight: FontWeight.w900,
          color: Color(0xFF1D276E),
        ),
      ),
      const SizedBox(height: 18),
      const _FeatureContainer(
        title: 'Documents',
        icon: Icons.description_outlined,
        chips: ['Lyrics', 'Playlists', 'Library'],
      ),
      const SizedBox(height: 12),
      const _FeatureContainer(
        title: 'Posts',
        icon: Icons.photo_library_outlined,
        chips: ['Artist posts', 'Updates', 'Moments'],
      ),
      const SizedBox(height: 12),
      const _FeatureContainer(
        title: 'Schedule',
        icon: Icons.schedule_outlined,
        chips: ['Reminders', 'Calendar', 'History'],
      ),
      const SizedBox(height: 18),
      Row(children: ['Free', 'Basics', 'Premium'].map(_planButton).toList()),
      const SizedBox(height: 16),
      _PlanDetailsCard(plan: selected),
      const SizedBox(height: 18),
_PrimaryButton(
         label: selected.continueLabel,
         onPressed: () {
           if (selected.name == 'Free') {
             Navigator.of(
               context,
             ).push(MaterialPageRoute(builder: (_) => const FreePlanPremiumFeatureScreen()));
           } else {
             ScaffoldMessenger.of(context).showSnackBar(
               SnackBar(
                 content: Text('${selected.continueLabel} selected'),
                 backgroundColor: const Color(0xFF4565F2),
                 behavior: SnackBarBehavior.floating,
               ),
             );
           }
         },
       ),
      const SizedBox(height: 12),
      _PlanDots(step: _step, total: 2),
    ];
  }

  Widget _planButton(String label) {
    final selected = _selectedPlan == label;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton(
          onPressed: () => setState(() => _selectedPlan = label),
          style: ElevatedButton.styleFrom(
            backgroundColor: selected ? const Color(0xFF4565F2) : Colors.white,
            foregroundColor: selected ? Colors.white : const Color(0xFF23308A),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: selected
                    ? const Color(0xFF4565F2)
                    : const Color(0xFFD6E1FF),
              ),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
          ),
        ),
      ),
    );
  }
}

class _PlanDetailsModel {
  const _PlanDetailsModel({
    required this.name,
    required this.heading,
    required this.price,
    required this.period,
    required this.features,
    required this.continueLabel,
  });

  final String name;
  final String heading;
  final String price;
  final String period;
  final List<String> features;
  final String continueLabel;
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CircleButton(icon: Icons.arrow_back_ios_new_rounded, onTap: onBack),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1D276E),
            ),
          ),
        ),
        const SizedBox(width: 56),
      ],
    );
  }
}

class _PlanDots extends StatelessWidget {
  const _PlanDots({required this.step, required this.total});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        total,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: step == index ? 26 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: step == index
                ? const Color(0xFF4565F2)
                : const Color(0xFFD6E1FF),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}

class _FeatureContainer extends StatelessWidget {
  const _FeatureContainer({
    required this.title,
    required this.icon,
    required this.chips,
  });

  final String title;
  final IconData icon;
  final List<String> chips;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD6E1FF)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF4565F2).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: const Color(0xFF4565F2), size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF1D276E),
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: chips
                      .map(
                        (chip) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4FFE8),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            chip,
                            style: const TextStyle(
                              color: Color(0xFF23308A),
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanDetailsCard extends StatelessWidget {
  const _PlanDetailsCard({required this.plan});

  final _PlanDetailsModel plan;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFD6E1FF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x184565F2),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            plan.heading,
            style: const TextStyle(
              color: Color(0xFF1D276E),
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                '?',
                style: TextStyle(
                  color: Color(0xFF4565F2),
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 2),
              Text(
                plan.price.replaceAll('?', ''),
                style: const TextStyle(
                  color: Color(0xFF4565F2),
                  fontSize: 46,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.5,
                ),
              ),
              Text(
                ' ${plan.period}',
                style: const TextStyle(
                  color: Color(0xFF60709A),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          for (final feature in plan.features) ...[
            Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF80DE4D),
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    feature,
                    style: const TextStyle(
                      color: Color(0xFF23308A),
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4565F2),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFD6E1FF)),
        ),
        child: Icon(icon, color: const Color(0xFF4565F2), size: 20),
      ),
    );
  }
}

class FreePlanPremiumFeatureScreen extends StatelessWidget {
  const FreePlanPremiumFeatureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF6FFE9), Color(0xFFE7FFC8), Color(0xFFD7F76B)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TopBar(
                  title: 'Free Plan',
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(height: 24),
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/images/free plan images.png',
                      height: 180,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.music_note_rounded,
                        size: 100,
                        color: Color(0xFF4565F2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: const Color(0xFFD6E1FF)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x184565F2),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF80DE4D),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Current Plan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            '₹',
                            style: TextStyle(
                              color: Color(0xFF80DE4D),
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Text(
                            '99',
                            style: TextStyle(
                              color: Color(0xFF80DE4D),
                              fontSize: 46,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.5,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            '/month',
                            style: TextStyle(
                              color: Color(0xFF60709A),
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _FeatureRow(
                        text: 'Shuffle Play',
                      ),
                      _FeatureRow(
                        text: 'Personalized Playlists',
                      ),
                      _FeatureRow(
                        text: 'Ad-supported',
                      ),
                      _FeatureRow(
                        text: 'Standard Audio Quality',
                      ),
                      const SizedBox(height: 24),
SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Get.offAll(() => const AppShell());
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF80DE4D),
                            foregroundColor: const Color(0xFF1F2870),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text(
                            'Start Listening',
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Upgrade anytime for ad-free music',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF60709A),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: const Color(0xFFD6E1FF)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFF80DE4D).withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.music_note_rounded,
                          color: Color(0xFF80DE4D),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Global Access',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1D276E),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              '80M+ Track Available',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF60709A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF80DE4D),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF23308A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
