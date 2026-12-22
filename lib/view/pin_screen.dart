import 'package:flutter/material.dart';
import 'package:flutter_playback_music/theme/playback_theme.dart';

class PinScreen extends StatefulWidget {
  const PinScreen({super.key});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  final List<String> _pin = [];
  final int _pinLength = 4;

  void _addNumber(String number) {
    if (_pin.length < _pinLength) {
      setState(() {
        _pin.add(number);
      });
    }
    if (_pin.length == _pinLength) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          Navigator.of(context).pop();
        }
      });
    }
  }

  void _removeLast() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin.removeLast();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: PlaybackTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              _TopBar(onBack: () => Navigator.of(context).maybePop()),
              const SizedBox(height: 40),
              const Text(
                'Set a PIN',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1D276E),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Keep your account secure with a 4-digit PIN',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF60709A),
                ),
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pinLength,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: index < _pin.length
                          ? const Color(0xFF80DE4D)
                          : Colors.white.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFD6E1FF),
                        width: 1,
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              _buildNumpad(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumpad() {
    return Column(
      children: [
        for (var row = 0; row < 4; row++)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var col = 0; col < 3; col++) ...[
                if (row == 3 && col == 0)
                  _buildBackButton()
                else if (row == 3 && col == 2)
                  _buildButton('0')
                else if (row == 3 && col == 1)
                  _buildButton('.')
                else
                  _buildButton('${row * 3 + col + 1}'),
                if (col < 2) const SizedBox(width: 40),
              ],
            ],
          ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildButton(String text) {
    return GestureDetector(
      onTap: () => _addNumber(text),
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFD6E1FF)),
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1D276E),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return GestureDetector(
      onTap: _removeLast,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFD6E1FF)),
        ),
        child: const Icon(
          Icons.backspace_outlined,
          color: Color(0xFF4565F2),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 16),
        GestureDetector(
          onTap: onBack,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFD6E1FF)),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF4565F2),
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}