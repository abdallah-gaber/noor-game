import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/curriculum.dart';
import '../home/noor_lantern.dart';
import '../progress/lesson_progress.dart';
import '../progress/progress_store.dart';
import '../progress/reward_store.dart';
import 'local_world_art.dart';

const _parchment = Color(0xFFFFE9BC);
const _unavailable = 'غير متاح بعد';
const _back = 'إلى خريطة العوالم';

class LocalWorldMap extends ConsumerWidget {
  const LocalWorldMap({
    super.key,
    required this.world,
    required this.onExit,
    this.reviewMission,
  });

  final WorldId world;
  final VoidCallback onExit;
  final ({LocalLandmark landmark, String progressId, VoidCallback onOpen})?
  reviewMission;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String? reviewStatus;
    final review = reviewMission;
    if (review != null) {
      final mission = review.progressId;
      final completed =
          ref
              .watch(progressProvider(ProgressScope.preview))
              .asData
              ?.value
              .records[mission]
              ?.completed ==
          true;
      final rewards = completed
          ? ref.watch(previewRewardsProvider).asData?.value
          : null;
      reviewStatus = !completed
          ? 'مراجعة البالغين'
          : rewards?.independentCompletions.contains(mission) == true
          ? 'أكملتها بنفسك'
          : rewards?.starsByLesson.containsKey(mission) == true
          ? 'أكملتها مع نور'
          : 'اكتملت المهمة';
    }
    final (ink, landmarks) = switch (world) {
      WorldId.iman => (
        const Color(0xFF184A56),
        const [
          (LocalLandmark.observatory, 'مرصد الجبل', 'إطلالة على الجبال.'),
          (LocalLandmark.garden, 'حديقة الندى', 'حديقة هادئة بجوار الماء.'),
          (LocalLandmark.bridge, 'جسر الوادي', 'جسر فوق مجرى الماء.'),
        ],
      ),
      WorldId.seerah => (
        const Color(0xFF633C30),
        const [
          (LocalLandmark.arch, 'ممرّ الصخور', 'ممرّ بين الصخور الرملية.'),
          (LocalLandmark.crossing, 'مفترق الدروب', 'هنا تلتقي الدروب.'),
          (LocalLandmark.oasis, 'عين الماء', 'نخيل وماء بين الرمال.'),
        ],
      ),
      WorldId.exemplars => (
        const Color(0xFF523653),
        const [
          (LocalLandmark.orchard, 'البستان', 'أشجار مثمرة وظلّ لطيف.'),
          (LocalLandmark.library, 'المكتبة', 'مكان هادئ للقراءة.'),
          (LocalLandmark.scrolls, 'ركن اللفائف', 'لفائف على طاولة خشبية.'),
        ],
      ),
      WorldId.ibadah => throw StateError('Worship uses its existing map'),
    };
    return Scaffold(
      backgroundColor: ink,
      body: SafeArea(
        minimum: const EdgeInsets.all(10),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1360),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final w = bounds.maxWidth;
                final wide = w >= 660 && bounds.maxHeight < w * 1.2;
                final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                final header = math.max(62.0, 36 * scale + 12);
                final h = math.max(
                  bounds.maxHeight - header,
                  (wide ? 418.0 : 553.0) + math.max(0, scale - 1) * 128,
                );
                final feet = switch ((world, wide)) {
                  (WorldId.iman, true) => [
                    Offset(w * .24, h * .40),
                    Offset(w * .48, h * .70),
                    Offset(w * .76, h * .43),
                  ],
                  (WorldId.seerah, true) => [
                    Offset(w * .76, h * .43),
                    Offset(w * .50, h * .65),
                    Offset(w * .23, h * .47),
                  ],
                  (_, true) => [
                    Offset(w * .76, h * .43),
                    Offset(w * .23, h * .40),
                    Offset(w * .49, h * .70),
                  ],
                  (WorldId.iman, false) => [
                    Offset(w * .31, h * .31),
                    Offset(w * .72, h * .53),
                    Offset(w * .32, h * .74),
                  ],
                  (WorldId.seerah, false) => [
                    Offset(w * .68, h * .31),
                    Offset(w * .30, h * .53),
                    Offset(w * .67, h * .74),
                  ],
                  (_, false) => [
                    Offset(w * .30, h * .32),
                    Offset(w * .69, h * .53),
                    Offset(w * .32, h * .75),
                  ],
                };
                final noor = wide
                    ? Offset(w * .88, h * .82)
                    : Offset(
                        w * (world == WorldId.seerah ? .23 : .77),
                        h * .87,
                      );
                final noorSize = wide ? 110.0 : 84.0;
                final trail = [
                  noor,
                  for (final index
                      in wide && world == WorldId.iman
                          ? [2, 1, 0]
                          : wide && world == WorldId.exemplars
                          ? [0, 2, 1]
                          : wide
                          ? [0, 1, 2]
                          : [2, 1, 0])
                    feet[index],
                ];
                final target = math.min(w * (wide ? .30 : .52), 256.0);
                final artWidth = math.min(w * (wide ? .22 : .43), 193.0);

                return Column(
                  children: [
                    SizedBox(
                      height: header,
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: _back,
                            onPressed: onExit,
                            style: IconButton.styleFrom(
                              minimumSize: const Size.square(48),
                              foregroundColor: _parchment,
                            ),
                            icon: const BackButtonIcon(),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                world.title,
                                style: const TextStyle(
                                  color: _parchment,
                                  fontSize: 25,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: SizedBox(
                          width: w,
                          height: h,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(23),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                RepaintBoundary(
                                  child: CustomPaint(
                                    painter: LocalWorldLandscape(world, trail),
                                  ),
                                ),
                                Positioned(
                                  left: noor.dx - noorSize / 2,
                                  top: noor.dy - noorSize * .84,
                                  child: IgnorePointer(
                                    child: NoorReaction(
                                      mood: NoorMood.curious,
                                      size: noorSize,
                                      playOnEntry: true,
                                    ),
                                  ),
                                ),
                                for (final (i, entry) in landmarks.indexed)
                                  Positioned(
                                    left: feet[i].dx - target / 2,
                                    top: feet[i].dy - artWidth * .64,
                                    width: target,
                                    child: _LandmarkSign(
                                      landmark: entry,
                                      ink: ink,
                                      artWidth: artWidth,
                                      onReview: entry.$1 == review?.landmark
                                          ? review?.onOpen
                                          : null,
                                      reviewStatus: entry.$1 == review?.landmark
                                          ? reviewStatus
                                          : null,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _LandmarkSign extends StatelessWidget {
  const _LandmarkSign({
    required this.landmark,
    required this.ink,
    required this.artWidth,
    required this.onReview,
    required this.reviewStatus,
  });

  final (LocalLandmark, String, String) landmark;
  final Color ink;
  final double artWidth;
  final VoidCallback? onReview;
  final String? reviewStatus;

  @override
  Widget build(BuildContext context) {
    final (art, label, description) = landmark;
    void inspect() => showDialog<void>(
      context: context,
      animationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (context) => AlertDialog(
        backgroundColor: _parchment,
        title: Text(label, style: TextStyle(color: ink)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 144,
              height: 100,
              child: CustomPaint(painter: LocalLandmarkArt(art)),
            ),
            Text(description, style: TextStyle(color: ink)),
            Text(
              'المهمّة غير متاحة بعد.',
              style: TextStyle(color: ink, fontWeight: FontWeight.w800),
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

    final onTap = onReview ?? inspect;
    return Semantics(
      button: true,
      label: label,
      value: reviewStatus ?? _unavailable,
      hint: onReview == null ? 'اعرض وصف المكان' : 'افتح مراجعة البالغين',
      onTap: onTap,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          excludeFromSemantics: true,
          borderRadius: BorderRadius.circular(20),
          focusColor: const Color(0xA0FFF1B8),
          highlightColor: const Color(0x60FFF1B8),
          onTap: onTap,
          child: ExcludeSemantics(
            child: Column(
              children: [
                SizedBox(
                  width: artWidth,
                  height: artWidth * .70,
                  child: CustomPaint(painter: LocalLandmarkArt(art)),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(7, 3, 7, 5),
                  decoration: BoxDecoration(
                    color: _parchment,
                    border: Border.all(color: ink, width: 1.2),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: ink.withValues(alpha: .65),
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ink,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            onReview == null
                                ? Icons.lock_outline_rounded
                                : Icons.visibility_outlined,
                            size: 13,
                            color: ink,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              reviewStatus ?? _unavailable,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: ink,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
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
