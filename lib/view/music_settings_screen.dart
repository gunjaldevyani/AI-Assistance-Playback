import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../controllers/songs_controllers.dart';
import '../theme/playback_theme.dart';

class MusicSettingsScreen extends GetView<SongsController> {
  const MusicSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const labels = ['5m', '15m', '30m', '1h'];
    const values = [5, 15, 30, 60];
    const eqLabels = ['60Hz', '250Hz', '1kHz', '4kHz', '16kHz'];
    const presets = ['Custom', 'Bass Boost', 'Acoustic', 'Vocal'];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: PlaybackTheme.backgroundGradient),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              _DarkPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sleep Timer',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Obx(
                        () => Container(
                          width: 148,
                          height: 148,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF2B2F5E),
                              width: 6,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${controller.sleepTimerMinutes.value}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const Text(
                                'minutes',
                                style: TextStyle(
                                  color: Color(0xFFADB5DA),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Obx(
                      () => Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(values.length, (index) {
                          final active =
                              controller.sleepTimerMinutes.value ==
                              values[index];
                          return _TimerChip(
                            label: labels[index],
                            active: active,
                            onTap: () =>
                                controller.setSleepTimer(values[index]),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: _TimerChip(
                        label: 'End of song',
                        active: false,
                        onTap: () => controller.setSleepTimer(0),
                        wide: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _DarkPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Equalizer',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Obx(
                          () => Text(
                            controller.equalizerPreset.value,
                            style: const TextStyle(
                              color: Color(0xFFADB5DA),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Obx(
                        () => Row(
                          children: [
                            for (final preset in presets) ...[
                              _PresetChip(
                                label: preset,
                                active:
                                    controller.equalizerPreset.value == preset,
                                onTap: () =>
                                    controller.selectEqualizerPreset(preset),
                              ),
                              if (preset != presets.last)
                                const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Obx(
                      () => Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(eqLabels.length, (index) {
                          return _EqualizerBand(
                            label: eqLabels[index],
                            value: controller.equalizerBands[index],
                            onChanged: (value) =>
                                controller.updateEqualizerBand(index, value),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Obx(
                  () => Column(
                    children: [
                      _SettingsSwitch(
                        icon: Icons.play_circle_outline_rounded,
                        title: 'Autoplay Next Song',
                        value: controller.autoplayNextSong.value,
                        onChanged: controller.setAutoplayNextSong,
                      ),
                      _SettingsSwitch(
                        icon: Icons.opacity_rounded,
                        title: 'Crossfade',
                        value: controller.crossfadeEnabled.value,
                        onChanged: controller.setCrossfadeEnabled,
                      ),
                      _SettingsSwitch(
                        icon: Icons.repeat_rounded,
                        title: 'Repeat Playlist',
                        value: controller.repeatPlaylist.value,
                        onChanged: controller.setRepeatPlaylist,
                      ),
                      _SettingsSwitch(
                        icon: Icons.shuffle_rounded,
                        title: 'Shuffle Mode',
                        value: controller.shuffleMode.value,
                        onChanged: controller.setShuffleMode,
                      ),
                      const SizedBox(height: 6),
                      _QualityPicker(
                        value: controller.audioQuality.value,
                        onChanged: controller.setAudioQuality,
                      ),
                      const SizedBox(height: 6),
                      _CrossfadeSlider(
                        value: controller.crossfadeSeconds.value,
                        onChanged: controller.setCrossfadeSeconds,
                      ),
                      const SizedBox(height: 8),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFEEF2FF),
                          child: Icon(
                            Icons.history_rounded,
                            color: PlaybackTheme.primary,
                          ),
                        ),
                        title: const Text(
                          'Clear Recently Played',
                          style: TextStyle(
                            color: PlaybackTheme.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Text(
                          'Remove ${controller.recentlyPlayedSongIds.length} items from history',
                          style: const TextStyle(color: PlaybackTheme.muted),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: PlaybackTheme.primary,
                        ),
                        onTap: () {
                          controller.recentlyPlayedSongIds.clear();
                          GetStorage().remove('recently_played_song_ids');
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Recently played history cleared'),
                              backgroundColor: PlaybackTheme.primary,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DarkPanel extends StatelessWidget {
  const _DarkPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF16193F),
        borderRadius: BorderRadius.circular(28),
      ),
      child: child,
    );
  }
}

class _TimerChip extends StatelessWidget {
  const _TimerChip({
    required this.label,
    required this.active,
    required this.onTap,
    this.wide = false,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: wide ? 96 : 56,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? PlaybackTheme.primary : const Color(0xFF2A305E),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? PlaybackTheme.primary : const Color(0xFF2A305E),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _EqualizerBand extends StatelessWidget {
  const _EqualizerBand({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 42,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 140,
            child: RotatedBox(
              quarterTurns: 3,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  activeTrackColor: const Color(0xFF3B426F),
                  inactiveTrackColor: const Color(0xFF3B426F),
                  thumbColor: PlaybackTheme.accent,
                  overlayColor: Colors.transparent,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 8,
                  ),
                ),
                child: Slider(
                  value: value,
                  min: 0,
                  max: 1,
                  onChanged: onChanged,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF8E98C2),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSwitch extends StatelessWidget {
  const _SettingsSwitch({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      value: value,
      onChanged: onChanged,
      activeTrackColor: PlaybackTheme.primary,
      activeColor: Colors.white,
      secondary: CircleAvatar(
        backgroundColor: const Color(0xFFEEF2FF),
        child: Icon(icon, color: PlaybackTheme.primary),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: PlaybackTheme.ink,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _QualityPicker extends StatelessWidget {
  const _QualityPicker({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const options = ['High', 'Normal', 'Data Saver'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Audio Quality',
          style: TextStyle(
            color: PlaybackTheme.ink,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options)
              ChoiceChip(
                label: Text(option),
                selected: value == option,
                onSelected: (_) => onChanged(option),
                selectedColor: PlaybackTheme.primary,
                labelStyle: TextStyle(
                  color: value == option ? Colors.white : PlaybackTheme.ink,
                  fontWeight: FontWeight.w700,
                ),
                backgroundColor: const Color(0xFFF0F3FF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _CrossfadeSlider extends StatelessWidget {
  const _CrossfadeSlider({required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Crossfade Duration: ${value.toStringAsFixed(0)} seconds',
          style: const TextStyle(
            color: PlaybackTheme.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        Slider(
          value: value,
          min: 0,
          max: 12,
          divisions: 12,
          activeColor: PlaybackTheme.primary,
          inactiveColor: const Color(0xFFD7DEFF),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
