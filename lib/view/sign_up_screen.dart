import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/songs_controllers.dart';
import '../services/api_service.dart';
import 'app_shell.dart';
import 'widgets/playback_logo.dart';

enum _SignUpScreenMode {
  signUp,
  login,
  emailSent,
  phoneNumber,
  phoneCode,
  createAccount,
  onboarding,
  greatPicksSplash,
  loadingMusic,
}

class _Country {
  const _Country({required this.name, required this.dialCode});

  final String name;
  final String dialCode;

  String get dialCodeWithPlus => '+$dialCode';
}

class _GenreOption {
  const _GenreOption({
    required this.id,
    required this.name,
    required this.language,
    required this.accent,
  });

  final String id;
  final String name;
  final String language;
  final int accent;
}

class _PlanOption {
  const _PlanOption({
    required this.name,
    required this.subtitle,
    required this.price,
  });

  final String name;
  final String subtitle;
  final String price;
}

class _ArtistOption {
  const _ArtistOption({
    required this.id,
    required this.name,
    required this.language,
    required this.accent,
  });

  final String id;
  final String name;
  final String language;
  final int accent;
}

class _QuestionTitle extends StatelessWidget {
  const _QuestionTitle({required this.number, required this.title});

  final String number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: Color(0xFF4565F2),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF1D276E),
              fontWeight: FontWeight.w900,
              fontSize: 17,
            ),
          ),
        ),
      ],
    );
  }
}

class _SelectableCard extends StatelessWidget {
  const _SelectableCard({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF4565F2) : const Color(0xFFF4FFE8),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? const Color(0xFF4565F2) : const Color(0xFFD6E1FF),
          ),
        ),
        child: child,
      ),
    );
  }
}

class _NetworkAvatar extends StatelessWidget {
  const _NetworkAvatar({
    required this.name,
    required this.accent,
    required this.size,
  });

  final String name;
  final int accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color =
        '#${Color(accent).toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
    final encoded = Uri.encodeComponent(name);
    return ClipOval(
      child: Image.network(
        'https://ui-avatars.com/api/?name=$encoded&background=$color&color=fff&size=240&bold=true',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Color(accent),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleLogoWidget extends StatelessWidget {
  const _GoogleLogoWidget({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 2.86,
      height: size,
      child: Image.network(
        'https://www.gstatic.com/images/branding/googlelogo/2x/googlelogo_color_92x30dp.png',
        width: size * 2.86,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const _FallbackGoogleLogo(),
      ),
    );
  }
}

class _FallbackGoogleLogo extends StatelessWidget {
  const _FallbackGoogleLogo();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'G',
      style: TextStyle(
        color: Color(0xFF4285F4),
        fontWeight: FontWeight.w900,
        fontSize: 24,
      ),
    );
  }
}

class _OnboardingDots extends StatelessWidget {
  const _OnboardingDots({required this.step, required this.total});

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
          width: step == index ? 24 : 8,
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

class _OnboardingPlanStep extends StatelessWidget {
  const _OnboardingPlanStep({
    required this.selectedPlan,
    required this.onPlanSelected,
  });

  final String selectedPlan;
  final ValueChanged<String> onPlanSelected;

  @override
  Widget build(BuildContext context) {
    final plans = _SignUpScreenState._plans;
    return Column(
      children: [
        const Text(
          'Choose a Subscription Plan',
          style: TextStyle(
            color: Color(0xFF1D276E),
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 20),
        ...plans.map((plan) {
          final selected = selectedPlan == plan.name;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _PlanCard(
              plan: plan,
              selected: selected,
              onTap: () => onPlanSelected(plan.name),
            ),
          );
        }),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  final _PlanOption plan;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF4565F2) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? const Color(0xFF4565F2) : const Color(0xFFD6E1FF),
          ),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x334565F2),
                    blurRadius: 18,
                    offset: Offset(0, 10),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.name,
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF1D276E),
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    plan.subtitle,
                    style: TextStyle(
                      color: selected
                          ? Colors.white70
                          : const Color(0xFF60709A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              plan.price,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF4565F2),
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingNotificationStep extends StatelessWidget {
  const _OnboardingNotificationStep({
    required this.enabled,
    required this.onNotificationsChanged,
  });

  final bool enabled;
  final ValueChanged<bool> onNotificationsChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Enable Notifications',
          style: TextStyle(
            color: Color(0xFF1D276E),
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Get alerts for new releases, recommendations, and Playback updates.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF60709A),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 34),
        _ToggleRow(
          enabled: enabled,
          title: 'New releases and recommendations',
          onChanged: onNotificationsChanged,
        ),
      ],
    );
  }
}

class _OnboardingPersonalizationStep extends StatelessWidget {
  const _OnboardingPersonalizationStep({
    required this.enabled,
    required this.onPersonalizationChanged,
  });

  final bool enabled;
  final ValueChanged<bool> onPersonalizationChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Allow Music Personalization',
          style: TextStyle(
            color: Color(0xFF1D276E),
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Use your artist choices to create smarter playlists and home picks.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF60709A),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 34),
        _ToggleRow(
          enabled: enabled,
          title: 'Personalize my music experience',
          onChanged: onPersonalizationChanged,
        ),
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.enabled,
    required this.title,
    required this.onChanged,
  });

  final bool enabled;
  final String title;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD6E1FF)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF1D276E),
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
          Switch(
            value: enabled,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: const Color(0xFF4565F2),
          ),
        ],
      ),
    );
  }
}

class _OnboardingArtistStep extends StatelessWidget {
  const _OnboardingArtistStep({
    required this.selectedLanguage,
    required this.selectedArtistIds,
    required this.featuredArtistId,
    required this.relatedArtists,
    required this.onLanguageSelected,
    required this.onArtistSelected,
    required this.onRelatedArtistSelected,
  });

  final String selectedLanguage;
  final Set<String> selectedArtistIds;
  final String? featuredArtistId;
  final List<_ArtistOption> relatedArtists;
  final ValueChanged<String> onLanguageSelected;
  final ValueChanged<_ArtistOption> onArtistSelected;
  final ValueChanged<_ArtistOption> onRelatedArtistSelected;

  @override
  Widget build(BuildContext context) {
    final languages = const ['For You', 'Hindi', 'Marathi', 'Gujarati'];
    final artists = _SignUpScreenState.artistsForLanguage(selectedLanguage);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose 3 or more artists',
          style: TextStyle(
            color: Color(0xFF1D276E),
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: languages.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final language = languages[index];
              final selected = selectedLanguage == language;
              return ChoiceChip(
                label: Text(language),
                selected: selected,
                selectedColor: const Color(0xFF4565F2),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : const Color(0xFF60709A),
                  fontWeight: FontWeight.w800,
                ),
                onSelected: (_) => onLanguageSelected(language),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        Text(
          '${selectedArtistIds.length} selected',
          style: const TextStyle(
            color: Color(0xFF60709A),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.82,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: artists.length,
            itemBuilder: (_, index) {
              final artist = artists[index];
              final selected = selectedArtistIds.contains(artist.id);
              return _SelectableCard(
                selected: selected,
                onTap: () => onArtistSelected(artist),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _NetworkAvatar(
                      name: artist.name,
                      accent: artist.accent,
                      size: 56,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      artist.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF1D276E),
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      artist.language,
                      style: const TextStyle(
                        color: Color(0xFF60709A),
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        if (featuredArtistId != null) ...[
          const SizedBox(height: 14),
          const Text(
            'More artists like this',
            style: TextStyle(
              color: Color(0xFF1D276E),
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 118,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: relatedArtists.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, index) {
                final related = relatedArtists[index];
                return SizedBox(
                  width: 112,
                  child: _SelectableCard(
                    selected: selectedArtistIds.contains(related.id),
                    onTap: () => onRelatedArtistSelected(related),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _NetworkAvatar(
                          name: related.name,
                          accent: related.accent,
                          size: 44,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          related.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF1D276E),
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _displayNameController = TextEditingController();
  final PageController _onboardingPageController = PageController();

  bool _isPasswordVisible = false;
  bool _isSubmitting = false;
  _SignUpScreenMode _mode = _SignUpScreenMode.signUp;
  _Country _selectedCountry = _countries.first;
  String _verificationId = '';
  int? _resendToken;
  String _fullPhoneNumber = '';
  final GetStorage _storage = GetStorage();

  String _selectedGenreId = _genres.first.id;
  final Set<String> _selectedArtistIds = <String>{};
  String? _featuredArtistId;
  List<_ArtistOption> _relatedArtists = const <_ArtistOption>[];
  String _selectedLanguage = 'For You';
  String _selectedPlan = 'Free';
  bool _notificationsEnabled = true;
  bool _personalizationEnabled = true;
  int _onboardingStep = 0;
  Timer? _transitionTimer;

  static const List<_Country> _countries = [
    _Country(name: 'India', dialCode: '91'),
    _Country(name: 'United States', dialCode: '1'),
    _Country(name: 'United Kingdom', dialCode: '44'),
    _Country(name: 'Canada', dialCode: '1'),
    _Country(name: 'Australia', dialCode: '61'),
    _Country(name: 'United Arab Emirates', dialCode: '971'),
    _Country(name: 'Singapore', dialCode: '65'),
    _Country(name: 'Germany', dialCode: '49'),
    _Country(name: 'France', dialCode: '33'),
    _Country(name: 'Japan', dialCode: '81'),
    _Country(name: 'Brazil', dialCode: '55'),
    _Country(name: 'South Africa', dialCode: '27'),
    _Country(name: 'Pakistan', dialCode: '92'),
    _Country(name: 'Bangladesh', dialCode: '880'),
    _Country(name: 'Nepal', dialCode: '977'),
    _Country(name: 'Sri Lanka', dialCode: '94'),
    _Country(name: 'Malaysia', dialCode: '60'),
    _Country(name: 'Indonesia', dialCode: '62'),
    _Country(name: 'Thailand', dialCode: '66'),
    _Country(name: 'Philippines', dialCode: '63'),
    _Country(name: 'Vietnam', dialCode: '84'),
    _Country(name: 'Saudi Arabia', dialCode: '966'),
    _Country(name: 'Qatar', dialCode: '974'),
    _Country(name: 'Kuwait', dialCode: '965'),
    _Country(name: 'Oman', dialCode: '968'),
    _Country(name: 'Turkey', dialCode: '90'),
    _Country(name: 'Italy', dialCode: '39'),
    _Country(name: 'Spain', dialCode: '34'),
    _Country(name: 'Netherlands', dialCode: '31'),
    _Country(name: 'New Zealand', dialCode: '64'),
  ];

  static const List<_GenreOption> _genres = [
    _GenreOption(
      id: 'bollywood',
      name: 'Bollywood',
      language: 'Hindi',
      accent: 0xFF4565F2,
    ),
    _GenreOption(
      id: 'pop',
      name: 'Pop',
      language: 'Hindi / English',
      accent: 0xFF80DE4D,
    ),
    _GenreOption(
      id: 'indie',
      name: 'Indie',
      language: 'Indian',
      accent: 0xFF5C53CF,
    ),
    _GenreOption(
      id: 'devotional',
      name: 'Devotional',
      language: 'Hindi / Marathi',
      accent: 0xFF3178F6,
    ),
    _GenreOption(
      id: 'gujarati',
      name: 'Gujarati Folk',
      language: 'Gujarati',
      accent: 0xFF00A884,
    ),
    _GenreOption(
      id: 'marathi',
      name: 'Marathi Film',
      language: 'Marathi',
      accent: 0xFFF59E0B,
    ),
    _GenreOption(
      id: 'lofi',
      name: 'Lo-fi',
      language: 'For You',
      accent: 0xFF64748B,
    ),
    _GenreOption(
      id: 'classical',
      name: 'Classical',
      language: 'Indian',
      accent: 0xFF7C3AED,
    ),
  ];

  static const List<_PlanOption> _plans = [
    _PlanOption(name: 'Free', subtitle: 'Ad-supported playback', price: '₹0'),
    _PlanOption(
      name: 'Premium',
      subtitle: 'Ad-free high quality',
      price: '₹119/mo',
    ),
    _PlanOption(name: 'Family', subtitle: 'Up to 6 accounts', price: '₹179/mo'),
  ];

  static const List<_ArtistOption> _artists = [
    _ArtistOption(
      id: 'arijit',
      name: 'Arijit Singh',
      language: 'Hindi',
      accent: 0xFF4565F2,
    ),
    _ArtistOption(
      id: 'atif',
      name: 'Atif Aslam',
      language: 'Hindi',
      accent: 0xFF3178F6,
    ),
    _ArtistOption(
      id: 'shreya',
      name: 'Shreya Ghoshal',
      language: 'Hindi',
      accent: 0xFF80DE4D,
    ),
    _ArtistOption(
      id: 'darshan',
      name: 'Darshan Raval',
      language: 'Gujarati',
      accent: 0xFF5C53CF,
    ),
    _ArtistOption(
      id: 'armaan',
      name: 'Armaan Malik',
      language: 'Hindi',
      accent: 0xFF4268F6,
    ),
    _ArtistOption(
      id: 'dhvani',
      name: 'Dhvani Bhanushali',
      language: 'Gujarati',
      accent: 0xFF00A884,
    ),
    _ArtistOption(
      id: 'jubin',
      name: 'Jubin Nautiyal',
      language: 'Hindi',
      accent: 0xFF7C3AED,
    ),
    _ArtistOption(
      id: 'lata',
      name: 'Lata Mangeshkar',
      language: 'Marathi',
      accent: 0xFFF59E0B,
    ),
    _ArtistOption(
      id: 'ajay',
      name: 'Ajay Gogavale',
      language: 'Marathi',
      accent: 0xFFEA580C,
    ),
    _ArtistOption(
      id: 'kinjal',
      name: 'Kinjal Dave',
      language: 'Gujarati',
      accent: 0xFF10B981,
    ),
    _ArtistOption(
      id: 'kirtidan',
      name: 'Kirtidan Gadhvi',
      language: 'Gujarati',
      accent: 0xFF14B8A6,
    ),
    _ArtistOption(
      id: 'avadhoot',
      name: 'Avadhoot Gupte',
      language: 'Marathi',
      accent: 0xFFD946EF,
    ),
    _ArtistOption(
      id: 'sid',
      name: 'Sid Sriram',
      language: 'For You',
      accent: 0xFF0EA5E9,
    ),
    _ArtistOption(
      id: 'neeti',
      name: 'Neeti Mohan',
      language: 'Gujarati',
      accent: 0xFF22C55E,
    ),
  ];

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _codeController.dispose();
    _displayNameController.dispose();
    _onboardingPageController.dispose();
    _transitionTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_mode == _SignUpScreenMode.greatPicksSplash) {
      return _buildGreatPicksSplash();
    }

    if (_mode == _SignUpScreenMode.loadingMusic) {
      return _buildLoadingMusic();
    }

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
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: Get.back,
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: Color(0xFF1D276E),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
              ),
              _buildHeader(),
              if (_mode == _SignUpScreenMode.signUp) ..._buildSignUpForm(),
              if (_mode == _SignUpScreenMode.login) ..._buildLoginForm(),
              if (_mode == _SignUpScreenMode.emailSent)
                ..._buildEmailSentView(),
              if (_mode == _SignUpScreenMode.phoneNumber)
                ..._buildPhoneNumberForm(),
              if (_mode == _SignUpScreenMode.phoneCode)
                ..._buildPhoneCodeForm(),
              if (_mode == _SignUpScreenMode.createAccount)
                ..._buildCreateAccountView(),
              if (_mode == _SignUpScreenMode.onboarding)
                ..._buildOnboardingView(),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        const SizedBox(height: 32),
        const Text(
          'Join the Music Experience',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1D276E),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Sign up for unlimited musics',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF60709A),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildSignUpForm() {
    return [
      const SizedBox(height: 44),
      const Text(
        'Enter your email to get started. We\'ll confirm it later.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: Color(0xFF23308A),
        ),
      ),
      const SizedBox(height: 24),
      TextField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        decoration: _inputDecoration(
          hintText: 'Enter your email',
          prefixIcon: const Icon(Icons.email_outlined),
        ),
      ),
      const SizedBox(height: 18),
      _primaryButton(
        label: 'Continue',
        isLoading: _isSubmitting,
        onPressed: _continueWithEmail,
      ),
      const SizedBox(height: 22),
      Row(
        children: const [
          Expanded(child: Divider(color: Color(0xFFD6D1FF))),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'or',
              style: TextStyle(
                color: Color(0xFF60709A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: Divider(color: Color(0xFFD6D1FF))),
        ],
      ),
      const SizedBox(height: 22),
      _socialButton(
        icon: const Icon(Icons.phone_android_rounded),
        label: 'Sign up with Phone',
        backgroundColor: const Color(0xFFF4FFE8),
        foregroundColor: const Color(0xFF23308A),
        hasBorder: true,
        onPressed: () {
          setState(() => _mode = _SignUpScreenMode.phoneNumber);
        },
      ),
      const SizedBox(height: 12),
      _socialButton(
        icon: _GoogleLogoWidget(size: 30),
        label: 'Sign up with Google',
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF23308A),
        hasBorder: true,
      ),
      const SizedBox(height: 24),
      Center(
        child: TextButton(
          onPressed: () {
            setState(() => _mode = _SignUpScreenMode.login);
          },
          child: const Text(
            'Already a member? Sign In',
            style: TextStyle(
              color: Color(0xFF4565F2),
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildPhoneNumberForm() {
    return [
      const SizedBox(height: 44),
      const Text(
        'Enter your phone number',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w900,
          color: Color(0xFF1D276E),
        ),
      ),
      const SizedBox(height: 32),
      GestureDetector(
        onTap: _showCountryPicker,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            color: const Color(0xFFF4FFE8),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFD6E1FF)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.arrow_drop_down_circle_rounded,
                color: Color(0xFF4565F2),
                size: 26,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Country',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF60709A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_selectedCountry.name}  ${_selectedCountry.dialCodeWithPlus}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF23308A),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF60709A),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 18),
      TextField(
        controller: _phoneController,
        keyboardType: TextInputType.phone,
        decoration: _inputDecoration(
          hintText: '98765 43210',
          prefixIcon: Center(
            child: SizedBox(
              width: 56,
              child: Text(
                _selectedCountry.dialCodeWithPlus,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF23308A),
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      const Text(
        "We'll send a 6-digit code to this number.",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Color(0xFF60709A),
        ),
      ),
      const SizedBox(height: 28),
      _primaryButton(
        label: 'Next',
        isLoading: _isSubmitting,
        onPressed: _sendPhoneCode,
      ),
      const SizedBox(height: 16),
      Center(
        child: TextButton(
          onPressed: () {
            setState(() => _mode = _SignUpScreenMode.signUp);
          },
          child: const Text(
            'Use email instead',
            style: TextStyle(
              color: Color(0xFF4565F2),
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildPhoneCodeForm() {
    return [
      const SizedBox(height: 44),
      const Text(
        'Enter the code',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w900,
          color: Color(0xFF1D276E),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        'We sent a 6-digit code to $_fullPhoneNumber.',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Color(0xFF60709A),
        ),
      ),
      const SizedBox(height: 28),
      TextField(
        controller: _codeController,
        keyboardType: TextInputType.number,
        maxLength: 6,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w900,
          letterSpacing: 8,
          color: Color(0xFF23308A),
        ),
        decoration: _inputDecoration(
          hintText: '000000',
          prefixIcon: const Icon(Icons.lock_outline_rounded),
        ).copyWith(counterText: ''),
      ),
      const SizedBox(height: 24),
      _primaryButton(
        label: 'Next',
        isLoading: _isSubmitting,
        onPressed: _verifyPhoneCode,
      ),
      const SizedBox(height: 16),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextButton(
            onPressed: _isSubmitting ? null : _resendPhoneCode,
            child: const Text(
              'Resend code',
              style: TextStyle(
                color: Color(0xFF4565F2),
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          TextButton(
            onPressed: _isSubmitting
                ? null
                : () {
                    setState(() => _mode = _SignUpScreenMode.phoneNumber);
                  },
            child: const Text(
              'Edit phone number',
              style: TextStyle(
                color: Color(0xFF4565F2),
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildLoginForm() {
    return [
      const SizedBox(height: 44),
      const Text(
        'Enter your password',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w900,
          color: Color(0xFF1D276E),
        ),
      ),
      const SizedBox(height: 10),
      const Text(
        'Continue and we will open your email app for the verification code.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Color(0xFF60709A),
        ),
      ),
      const SizedBox(height: 28),
      TextField(
        controller: _passwordController,
        obscureText: !_isPasswordVisible,
        decoration: _inputDecoration(
          hintText: 'Enter your password',
          prefixIcon: const Icon(Icons.lock_outline_rounded),
          suffixIcon: IconButton(
            icon: Icon(
              _isPasswordVisible
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: const Color(0xFF60709A),
            ),
            onPressed: () {
              setState(() => _isPasswordVisible = !_isPasswordVisible);
            },
          ),
        ),
      ),
      const SizedBox(height: 24),
      _primaryButton(
        label: 'Continue',
        isLoading: _isSubmitting,
        onPressed: _continueWithEmail,
      ),
      const SizedBox(height: 14),
      _primaryButton(
        label: 'Open email app',
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF23308A),
        hasBorder: true,
        isLoading: _isSubmitting,
        onPressed: _openEmailApp,
      ),
    ];
  }

  List<Widget> _buildEmailSentView() {
    return [
      const SizedBox(height: 44),
      const Text(
        'Check your email',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w900,
          color: Color(0xFF1D276E),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        'We sent you an email with a link that will log you in at ${_emailController.text.trim().isEmpty ? 'your email' : _emailController.text.trim()}.',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Color(0xFF60709A),
        ),
      ),
      const SizedBox(height: 18),
      _emailImage(),
      const SizedBox(height: 18),
      _primaryButton(
        label: 'Open email app',
        isLoading: _isSubmitting,
        onPressed: _openEmailApp,
      ),
      const SizedBox(height: 16),
      Center(
        child: TextButton(
          onPressed: () {
            setState(() => _mode = _SignUpScreenMode.login);
          },
          child: const Text(
            'Back to login',
            style: TextStyle(
              color: Color(0xFF4565F2),
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildCreateAccountView() {
    return [
      const SizedBox(height: 36),
      const Text(
        'Create your Playback account',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w900,
          color: Color(0xFF1D276E),
        ),
      ),
      const SizedBox(height: 10),
      const Text(
        'Answer a few quick questions so Playback can start with music you love.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Color(0xFF60709A),
        ),
      ),
      const SizedBox(height: 26),
      _QuestionTitle(number: '1', title: 'What should we call you?'),
      const SizedBox(height: 12),
      TextField(
        controller: _displayNameController,
        textCapitalization: TextCapitalization.words,
        decoration: _inputDecoration(
          hintText: 'Your name',
          prefixIcon: const Icon(Icons.person_outline_rounded),
        ),
      ),
      const SizedBox(height: 26),
      _QuestionTitle(number: '2', title: "What's your favorite music genre?"),
      const SizedBox(height: 14),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 2.25,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: _genres.length,
        itemBuilder: (context, index) {
          final genre = _genres[index];
          final selected = _selectedGenreId == genre.id;
          return _SelectableCard(
            selected: selected,
            onTap: () => setState(() => _selectedGenreId = genre.id),
            child: Row(
              children: [
                _NetworkAvatar(
                  name: genre.name,
                  accent: genre.accent,
                  size: 38,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        genre.name,
                        style: const TextStyle(
                          color: Color(0xFF1D276E),
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        genre.language,
                        style: const TextStyle(
                          color: Color(0xFF60709A),
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      const SizedBox(height: 26),
      _QuestionTitle(
        number: '3',
        title: 'Which artists do you love listening to?',
      ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: _artists.take(10).map((artist) {
          final selected = _selectedArtistIds.contains(artist.id);
          return SizedBox(
            width: (MediaQuery.of(context).size.width - 60) / 2,
            child: _SelectableCard(
              selected: selected,
              onTap: () {
                setState(() {
                  if (selected) {
                    _selectedArtistIds.remove(artist.id);
                  } else {
                    _selectedArtistIds.add(artist.id);
                    _featuredArtistId = artist.id;
                    _relatedArtists = _relatedArtistsFor(artist);
                  }
                });
              },
              child: Row(
                children: [
                  _NetworkAvatar(
                    name: artist.name,
                    accent: artist.accent,
                    size: 42,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          artist.name,
                          style: const TextStyle(
                            color: Color(0xFF1D276E),
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          artist.language,
                          style: const TextStyle(
                            color: Color(0xFF60709A),
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
      const SizedBox(height: 24),
      const Text(
        "By creating an account, you agree to Playback's Terms of Use and Privacy Policy.",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF60709A),
        ),
      ),
      const SizedBox(height: 18),
      _primaryButton(
        label: 'Create account',
        isLoading: _isSubmitting,
        onPressed: _createAccount,
      ),
    ];
  }

  List<Widget> _buildOnboardingView() {
    final steps = const [
      'Choose a Subscription Plan',
      'Enable Notifications',
      'Allow Music Personalization',
      'Start Listening',
    ];

    return [
      const SizedBox(height: 26),
      const Text(
        'Welcome to Playback',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w900,
          color: Color(0xFF1D276E),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        steps[_onboardingStep],
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Color(0xFF60709A),
        ),
      ),
      const SizedBox(height: 20),
      SizedBox(
        height: MediaQuery.of(context).size.height * 0.56,
        child: PageView(
          controller: _onboardingPageController,
          onPageChanged: (index) {
            setState(() => _onboardingStep = index);
          },
          children: [
            _OnboardingPlanStep(
              selectedPlan: _selectedPlan,
              onPlanSelected: (plan) => setState(() => _selectedPlan = plan),
            ),
            _OnboardingNotificationStep(
              enabled: _notificationsEnabled,
              onNotificationsChanged: (value) {
                setState(() => _notificationsEnabled = value);
              },
            ),
            _OnboardingPersonalizationStep(
              enabled: _personalizationEnabled,
              onPersonalizationChanged: (value) {
                setState(() => _personalizationEnabled = value);
              },
            ),
            _OnboardingArtistStep(
              selectedLanguage: _selectedLanguage,
              selectedArtistIds: _selectedArtistIds,
              featuredArtistId: _featuredArtistId,
              relatedArtists: _relatedArtists,
              onLanguageSelected: (language) {
                setState(() => _selectedLanguage = language);
              },
              onArtistSelected: (artist) {
                setState(() {
                  _selectedArtistIds.add(artist.id);
                  _featuredArtistId = artist.id;
                  _relatedArtists = _relatedArtistsFor(artist);
                });
              },
              onRelatedArtistSelected: (artist) {
                setState(() => _selectedArtistIds.add(artist.id));
              },
            ),
          ],
        ),
      ),
      _OnboardingDots(step: _onboardingStep, total: steps.length),
      const SizedBox(height: 18),
      _primaryButton(
        label: _onboardingStep == 3 ? 'Done' : 'Next',
        isLoading: _isSubmitting,
        onPressed: _onOnboardingNext,
      ),
    ];
  }

  Widget _buildGreatPicksSplash() {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF7CE04F), Color(0xFF72D84A)],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PlaybackLogo(size: 130),
              SizedBox(height: 22),
              Text(
                'Great Picks',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingMusic() {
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
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 76,
                  height: 76,
                  child: CircularProgressIndicator(
                    strokeWidth: 5,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF4565F2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Loading your music',
                  style: TextStyle(
                    color: Color(0xFF1D276E),
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Preparing playlists for your taste',
                  style: TextStyle(
                    color: Color(0xFF60709A),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emailImage() {
    return Container(
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        color: const Color(0xFF4565F2).withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.mark_email_unread_rounded,
        size: 52,
        color: Color(0xFF4565F2),
      ),
    );
  }

  Widget _socialButton({
    required Widget icon,
    required String label,
    required Color backgroundColor,
    required Color foregroundColor,
    required bool hasBorder,
    VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed ?? () {},
        icon: icon,
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: hasBorder
                ? const BorderSide(color: Color(0xFFD6E1FF))
                : BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _primaryButton({
    required String label,
    required VoidCallback onPressed,
    Color backgroundColor = const Color(0xFF4565F2),
    Color foregroundColor = Colors.white,
    bool hasBorder = false,
    bool isLoading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: hasBorder
                ? const BorderSide(color: Color(0xFFD6E1FF))
                : BorderSide.none,
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required Widget prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF4FFE8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFD6E1FF)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFD6E1FF)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF4565F2)),
      ),
    );
  }

  void _showCountryPicker() {
    final TextEditingController searchController = TextEditingController();
    var searchText = '';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          final filteredCountries = _countries
              .where(
                (country) =>
                    country.name.toLowerCase().contains(searchText) ||
                    country.dialCode.contains(searchText),
              )
              .toList();

          return Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6E1FF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Choose country',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1D276E),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: searchController,
                  onChanged: (value) {
                    searchText = value.toLowerCase();
                    setSheetState(() {});
                  },
                  decoration: _inputDecoration(
                    hintText: 'Search country',
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.45,
                  child: ListView.separated(
                    itemCount: filteredCountries.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final country = filteredCountries[index];
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedCountry = country;
                          });
                          Navigator.pop(context);
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _selectedCountry == country
                                ? const Color(0xFFF4FFE8)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.arrow_drop_down_circle_rounded,
                                color: Color(0xFF4565F2),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  country.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF23308A),
                                  ),
                                ),
                              ),
                              Text(
                                '+${country.dialCode}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF60709A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ).whenComplete(searchController.dispose);
  }

  void _sendPhoneCode() {
    final phoneNumber = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (phoneNumber.length < 6) {
      Get.snackbar(
        'Invalid phone number',
        'Enter a valid phone number.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final fullPhoneNumber = '+${_selectedCountry.dialCode}$phoneNumber';
    _apiService.sendPhoneCode(
      phoneNumber: phoneNumber,
      countryCode: _selectedCountry.dialCode,
      onCodeSent: (verificationId, resendToken) {
        setState(() {
          _verificationId = verificationId;
          _resendToken = resendToken;
          _fullPhoneNumber = fullPhoneNumber;
          _isSubmitting = false;
          _mode = _SignUpScreenMode.phoneCode;
        });
      },
      onError: (message) {
        setState(() => _isSubmitting = false);
        Get.snackbar(
          'Unable to send code',
          message,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
    );
  }

  void _resendPhoneCode() {
    final phoneNumber = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (phoneNumber.isEmpty || _verificationId.isEmpty) {
      _sendPhoneCode();
      return;
    }

    setState(() => _isSubmitting = true);

    _apiService.sendPhoneCode(
      phoneNumber: phoneNumber,
      countryCode: _selectedCountry.dialCode,
      onCodeSent: (verificationId, resendToken) {
        setState(() {
          _verificationId = verificationId;
          _resendToken = resendToken ?? _resendToken;
          _isSubmitting = false;
        });
        Get.snackbar(
          'Code sent',
          'A new code has been sent to $_fullPhoneNumber.',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      onError: (message) {
        setState(() => _isSubmitting = false);
        Get.snackbar(
          'Unable to resend code',
          message,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
    );
  }

  void _verifyPhoneCode() async {
    final code = _codeController.text.replaceAll(RegExp(r'\D'), '');
    if (code.length != 6) {
      Get.snackbar(
        'Invalid code',
        'Enter the 6-digit code sent to your phone.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (_verificationId.isEmpty) {
      Get.snackbar(
        'Code not sent',
        'Request a new code and try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await _apiService.verifyPhoneCode(
        verificationId: _verificationId,
        smsCode: code,
      );
      setState(() => _mode = _SignUpScreenMode.createAccount);
    } catch (e) {
      setState(() => _isSubmitting = false);
      Get.snackbar(
        'Invalid code',
        'Please check the code and try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _continueWithEmail() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      Get.snackbar(
        'Email required',
        'Enter your email before continuing.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() => _mode = _SignUpScreenMode.emailSent);
    _openEmailApp();
  }

  void _createAccount() {
    final name = _displayNameController.text.trim();
    if (name.isEmpty) {
      Get.snackbar(
        'Name required',
        'Tell us what we should call you.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    _storage.write('signup_display_name', name);
    _storage.write('signup_email', _emailController.text.trim());
    _storage.write('signup_phone', _fullPhoneNumber);
    _storage.write('signup_genre', _selectedGenreId);
    _storage.write('signup_artists', _selectedArtistIds.toList());

    final controller = Get.find<SongsController>();
    unawaited(controller.updateProfileDisplayName(name));
    unawaited(controller.updateProfileEmail(_emailController.text.trim()));

    setState(() {
      _mode = _SignUpScreenMode.onboarding;
      _onboardingStep = 0;
    });
  }

  void _onOnboardingNext() {
    if (_onboardingStep < 3) {
      _onboardingPageController.nextPage(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeInOut,
      );
      return;
    }

    if (_selectedArtistIds.length < 3) {
      Get.snackbar(
        'Choose more artists',
        'Select at least 3 artists to continue.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    _storage.write('onboarding_plan', _selectedPlan);
    _storage.write('onboarding_notifications', _notificationsEnabled);
    _storage.write('onboarding_personalization', _personalizationEnabled);
    _storage.write('onboarding_language', _selectedLanguage);
    _storage.write('onboarding_artists', _selectedArtistIds.toList());

    _finishOnboarding();
  }

  void _finishOnboarding() {
    _transitionTimer?.cancel();
    setState(() => _mode = _SignUpScreenMode.greatPicksSplash);
    _transitionTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => _mode = _SignUpScreenMode.loadingMusic);
      _transitionTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) {
          Get.offAll(() => const AppShell());
        }
      });
    });
  }

  static List<_ArtistOption> artistsForLanguage(String language) {
    if (language == 'For You') {
      return _artists;
    }
    return _artists.where((artist) => artist.language == language).toList();
  }

  List<_ArtistOption> _relatedArtistsFor(_ArtistOption artist) {
    final related = _artists
        .where(
          (item) => item.id != artist.id && item.language == artist.language,
        )
        .take(3)
        .toList();

    if (related.length >= 3) {
      return related;
    }

    final remaining = _artists
        .where((item) => item.id != artist.id && !related.contains(item))
        .take(3 - related.length)
        .toList();

    return [...related, ...remaining];
  }

  Future<void> _openEmailApp() async {
    final email = _emailController.text.trim();
    final Uri uri = email.isNotEmpty
        ? Uri.parse('mailto:${Uri.encodeComponent(email)}')
        : Uri.parse('mailto:');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
