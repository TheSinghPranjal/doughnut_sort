import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/game_constants.dart';
import '../../../shared/audio/audio_service.dart';
import '../../../shared/widgets/glossy_button.dart';
import '../../../storage/local_storage_service.dart';
import '../../game/data/progress_repository.dart';
import '../../game/presentation/widgets/settings_popup.dart';
import 'widgets/home_logo.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(progressProvider);
    final saved =
        ref
                .read(localStorageProvider)
                .readJson(LocalStorageService.savedGameKey)?['level']
            as int?;
    final resumeLevel = (saved != null && p.isUnlocked(saved))
        ? saved
        : p.lastPlayedLevel
              .clamp(1, p.highestUnlockedLevel)
              .clamp(1, GameConstants.totalLevelCount);
    final stars = p.completedLevels.values.fold(0, (a, b) => a + b);
    final audio = ref.read(audioServiceProvider);

    final solved = p.completedLevels.length;
    final progress = solved / GameConstants.totalLevelCount;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/home_bg.png',
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, c) {
                final width = c.maxWidth.clamp(0.0, 420.0) * 0.86;
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Row(
                        children: [
                          _StarPill(stars: stars),
                          const Spacer(),
                          GlossyIconButton(
                            icon: Icons.settings_rounded,
                            size: 50,
                            semanticLabel: 'Settings',
                            onTap: () {
                              audio.play(Sfx.tap);
                              showSettingsPopup(context, inGame: false);
                            },
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SizedBox(
                        width: double.infinity,
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                            child: HomeLogo(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: width,
                      child: Column(
                        children: [
                          PillButton(
                            label: saved == resumeLevel
                                ? 'CONTINUE  ·  LEVEL $resumeLevel'
                                : 'PLAY  ·  LEVEL $resumeLevel',
                            icon: Icons.play_arrow_rounded,
                            height: 64,
                            fontSize: 21,
                            onTap: () {
                              audio.play(Sfx.tap);
                              context.go('/game/$resumeLevel');
                            },
                          ),
                          const SizedBox(height: 14),
                          PillButton(
                            label: 'LEVELS',
                            icon: Icons.grid_view_rounded,
                            colors: PillButton.purple,
                            onTap: () {
                              audio.play(Sfx.tap);
                              context.go('/levels');
                            },
                          ),
                          const SizedBox(height: 14),
                          Text(
                            '$solved of ${GameConstants.totalLevelCount} levels solved',
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _ProgressBar(value: progress),
                        ],
                      ),
                    ),
                    // Leave room for the corner doughnuts in the artwork.
                    SizedBox(height: (c.maxHeight * 0.17).clamp(80.0, 150.0)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StarPill extends StatelessWidget {
  const _StarPill({required this.stars});
  final int stars;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 5, 20, 5),
      decoration: BoxDecoration(
        color: AppColors.panel.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.7)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: AppColors.gold, size: 34),
          const SizedBox(width: 8),
          Text(
            '$stars',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    final v = value <= 0 ? 0.0 : value.clamp(0.06, 1.0);
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 16,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white, width: 1.5),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: v,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFB6F04A), Color(0xFF3CB52E)],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        const Icon(
          Icons.workspace_premium_rounded,
          color: AppColors.gold,
          size: 34,
        ),
      ],
    );
  }
}
