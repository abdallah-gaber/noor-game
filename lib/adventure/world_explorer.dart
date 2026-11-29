import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/curriculum.dart';
import '../home/noor_lantern.dart';
import '../progress/lesson_progress.dart';
import '../progress/progress_store.dart';
import '../progress/reward_store.dart';
import 'world_explorer_art.dart';
import 'worship_adventure_map.dart';
import 'wudu_discovery.dart';
import 'wudu_treasure.dart';

const _parchment = Color(0xFFFFE5B3);
const _pine = Color(0xFF263E35);

class WorldExplorer extends ConsumerWidget {
  const WorldExplorer({super.key, required this.onWorship});

  final VoidCallback onWorship;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider(ProgressScope.preview));
    final journey = progress.asData?.value;
    final completed =
        journey?.records[wuduMissionProgressId]?.completed == true;
    final rewards = completed
        ? ref.watch(previewRewardsProvider).asData?.value
        : null;
    final status = switch ((completed, rewards)) {
      (false, _) => (label: 'ابدأ الوضوء', icon: Icons.play_arrow_rounded),
      (true, final reward?)
          when reward.independentCompletions.contains(wuduMissionProgressId) =>
        (label: 'أكملتها بنفسك', icon: Icons.check_rounded),
      (true, final reward?)
          when reward.starsByLesson.containsKey(wuduMissionProgressId) =>
        (label: 'أكملتها مع نور', icon: Icons.check_rounded),
      (true, _) => (label: 'اكتملت المهمة', icon: Icons.check_rounded),
    };
    final gem =
        journey != null &&
        wuduTreasureState(journey) == WuduTreasureState.opened;
    return Scaffold(
      backgroundColor: _pine,
      body: SafeArea(
        minimum: const EdgeInsets.all(10),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1360),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final width = bounds.maxWidth;
                final wide = width >= 650;
                final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                // Let the map scroll when signs need more vertical space.
                final headerHeight = math.max(64.0, 38 * scale + 14);
                final mapHeight = math.max(
                  bounds.maxHeight - headerHeight,
                  (wide ? 420.0 : 550.0) + math.max(0.0, scale - 1) * 118,
                );
                return SingleChildScrollView(
                  key: const PageStorageKey('world-explorer-scroll'),
                  child: Column(
                    children: [
                      SizedBox(
                        height: headerHeight,
                        child: Row(
                          children: [
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Icon(
                                Icons.explore_outlined,
                                color: _parchment,
                                size: 28,
                              ),
                            ),
                            Expanded(
                              child: Semantics(
                                header: true,
                                child: const Text(
                                  'خريطة العوالم',
                                  style: TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w900,
                                    color: _parchment,
                                  ),
                                ),
                              ),
                            ),
                            const AdventureSoundButton(),
                            const SizedBox(width: 5),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: mapHeight,
                        width: width,
                        child: _map(
                          context,
                          Size(width, mapHeight),
                          wide: wide,
                          status: status,
                          completed: completed,
                          gem: gem,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _map(
    BuildContext context,
    Size size, {
    required bool wide,
    required ({String label, IconData icon}) status,
    required bool completed,
    required bool gem,
  }) {
    final w = size.width;
    final h = size.height;
    final places = {
      WorldId.ibadah: Offset(w * .76, h * (wide ? .42 : .325)),
      WorldId.iman: Offset(w * .25, h * (wide ? .37 : .37)),
      WorldId.seerah: Offset(w * .74, h * (wide ? .73 : .735)),
      WorldId.exemplars: Offset(w * .25, h * (wide ? .73 : .78)),
    };
    final crossroads = Offset(w * .50, h * .612);
    final signWidth = math.min(w * .47, 280.0);
    final artWidth = math.min(w * (wide ? .225 : .425), wide ? 216.0 : 180.0);
    final noorSize = wide ? 111.0 : 78.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(23),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(painter: ExplorerLandscape(places, crossroads)),
          ),
          Positioned(
            left: crossroads.dx - noorSize / 2,
            top: crossroads.dy - noorSize * .84,
            child: IgnorePointer(
              child: NoorReaction(
                mood: completed ? NoorMood.celebrating : NoorMood.curious,
                size: noorSize,
                playOnEntry: true,
              ),
            ),
          ),
          for (final MapEntry(key: world, value: foot) in places.entries)
            Positioned(
              left: foot.dx - signWidth / 2,
              top: foot.dy - artWidth * .64,
              width: signWidth,
              child: _ExplorerLandmark(
                world: world,
                artWidth: artWidth,
                label: world == WorldId.ibadah ? status.label : 'معاينة',
                icon: world == WorldId.ibadah
                    ? status.icon
                    : Icons.visibility_outlined,
                gem: world == WorldId.ibadah && gem,
                onPressed: world == WorldId.ibadah
                    ? onWorship
                    : () => _preview(context, world),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _preview(BuildContext context, WorldId world) =>
      showDialog<void>(
        context: context,
        animationStyle: MediaQuery.disableAnimationsOf(context)
            ? AnimationStyle.noAnimation
            : null,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFFFFEBD0),
          title: Text(world.title, style: const TextStyle(color: _pine)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 155,
                height: 112,
                child: CustomPaint(painter: ExplorerLandmarkArt(world)),
              ),
              const Text(
                'هذه معاينة. لا توجد مهمّة هنا بعد.',
                style: TextStyle(color: _pine),
              ),
            ],
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلى الخريطة'),
            ),
          ],
          scrollable: true,
        ),
      );
}

class _ExplorerLandmark extends StatelessWidget {
  const _ExplorerLandmark({
    required this.world,
    required this.artWidth,
    required this.label,
    required this.icon,
    required this.gem,
    required this.onPressed,
  });

  final WorldId world;
  final double artWidth;
  final String label;
  final IconData icon;
  final bool gem;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final available = world == WorldId.ibadah;
    final title = switch (world) {
      WorldId.iman => 'الإيمان',
      WorldId.ibadah => 'العبادة',
      WorldId.seerah => 'السيرة',
      WorldId.exemplars => 'القدوات',
    };
    final ink = switch (world) {
      WorldId.iman => const Color(0xFF4F4462),
      WorldId.ibadah => _pine,
      WorldId.seerah => const Color(0xFF6A3B2B),
      WorldId.exemplars => const Color(0xFF3B5035),
    };
    final paper = available ? const Color(0xFFFFCC70) : _parchment;
    return Semantics(
      button: true,
      label: world.title,
      value: gem ? '$label، جوهرة القطرة' : label,
      hint: available ? 'افتح خريطة الوضوء' : 'لا توجد مهمّة بعد',
      onTap: onPressed,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          excludeFromSemantics: true,
          focusColor: const Color(0xA0FFF1B8),
          highlightColor: const Color(0x60FFF1B8),
          borderRadius: BorderRadius.circular(18),
          onTap: onPressed,
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: artWidth,
                  height: artWidth * .71,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (available)
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              radius: .54,
                              colors: [Color(0xD9FFE697), Color(0x00FFE697)],
                            ),
                          ),
                        ),
                      CustomPaint(painter: ExplorerLandmarkArt(world)),
                      if (gem)
                        const PositionedDirectional(
                          end: 6,
                          bottom: 2,
                          child: WuduGem(size: 30),
                        ),
                    ],
                  ),
                ),
                Container(
                  constraints: const BoxConstraints(minWidth: 76),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.fromLTRB(8, 3, 8, 5),
                  decoration: BoxDecoration(
                    color: paper,
                    border: Border.all(color: ink, width: available ? 2 : 1),
                    borderRadius: BorderRadius.circular(13),
                    boxShadow: [
                      BoxShadow(
                        color: ink.withValues(alpha: .58),
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ink,
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          height: 1.18,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: 15, color: ink),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: ink,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                height: 1.23,
                              ),
                            ),
                          ),
                        ],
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
