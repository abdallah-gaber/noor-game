import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../content/curriculum.dart';
import '../content/packs/catalog.dart';
import '../home/adult_review_screen.dart';
import 'decision_content.dart';
import 'decision_mission.dart';
import 'local_world_art.dart';
import 'local_world_map.dart';
import 's11_content.dart';
import 's11_journey.dart';
import 'w05_content.dart';
import 'w05_mission.dart';
import 'world_explorer.dart';
import 'worship_adventure_map.dart';
import 'wudu_challenge.dart';
import 'wudu_discovery.dart';
import 'wudu_preview.dart';
import 'wudu_treasure.dart';

WuduDiscovery? approvedWudu(IntegratedCatalog catalog, Curriculum curriculum) {
  final lesson = curriculum.lesson(WorldId.ibadah, 'W06');
  return lesson == null ? null : WuduDiscovery.fromApproved(catalog, lesson);
}

GoRouter createAdventurePlaytestRouter({
  required IntegratedCatalog? catalog,
  bool adultReview = false,
}) {
  final discovery = catalog == null
      ? null
      : approvedWudu(catalog, catalog.toCurriculum());
  final parts = !adultReview || catalog == null || discovery == null
      ? null
      : W05Content.fromApproved(catalog);
  final story = !adultReview || catalog == null || discovery == null
      ? null
      : S11Content.fromApproved(catalog);
  final decisions = {
    if (adultReview && catalog != null && discovery != null)
      for (final world in [WorldId.iman, WorldId.exemplars])
        world: ?DecisionContent.fromApproved(catalog, world),
  };
  var adultConfirmed = false;
  return GoRouter(
    initialLocation: adultReview ? '/adult-review' : '/',
    redirect: (_, state) {
      if (!adultReview) return null;
      if (state.uri.path == '/adult-review') {
        adultConfirmed = false;
        return null;
      }
      return adultConfirmed ? null : '/adult-review';
    },
    overridePlatformDefaultLocation: true,
    onException: (_, _, router) => router.go('/'),
    routes: [
      if (adultReview)
        GoRoute(
          path: '/adult-review',
          builder: (context, _) => AdultReviewScreen(
            onConfirm: () {
              adultConfirmed = true;
              context.go('/');
            },
          ),
        ),
      GoRoute(
        path: '/',
        builder: (context, _) => discovery == null
            ? const Scaffold(
                body: SafeArea(
                  child: Center(child: Text('مغامرة الوضوء غير متاحة الآن.')),
                ),
              )
            : WorldExplorer(
                onWorld: (world) => context.go(
                  world == WorldId.ibadah ? '/worship' : '/${world.id}',
                ),
              ),
        routes: [
          if (discovery != null) ...[
            ...wuduAdventureRoutes(
              discovery,
              playtest: true,
              partsReview: parts,
            ),
            for (final world in [
              WorldId.iman,
              WorldId.seerah,
              WorldId.exemplars,
            ])
              GoRoute(
                path: world.id,
                pageBuilder: (context, state) {
                  final map = LocalWorldMap(
                    world: world,
                    onExit: () => context.go('/'),
                    reviewMission: switch ((world, decisions[world])) {
                      (WorldId.seerah, _) when story != null => (
                        landmark: LocalLandmark.oasis,
                        progressId: S11Content.progressId,
                        onOpen: () => context.go('/seerah/s11'),
                      ),
                      (_, final content?) => (
                        landmark: world == WorldId.iman
                            ? LocalLandmark.garden
                            : LocalLandmark.library,
                        progressId: content.progressId,
                        onOpen: () => context.go(
                          '/${world.id}/${content.id.toLowerCase()}',
                        ),
                      ),
                      _ => null,
                    },
                  );
                  return MediaQuery.disableAnimationsOf(context)
                      ? NoTransitionPage(key: state.pageKey, child: map)
                      : MaterialPage(key: state.pageKey, child: map);
                },
                routes: [
                  if (world == WorldId.seerah && story != null)
                    GoRoute(
                      path: 's11',
                      builder: (context, _) => S11Journey(
                        content: story,
                        onExit: () => context.go('/seerah'),
                      ),
                    ),
                  if (decisions[world] case final content?)
                    GoRoute(
                      path: content.id.toLowerCase(),
                      builder: (context, _) => DecisionMission(
                        content: content,
                        onExit: () => context.go('/${world.id}'),
                      ),
                    ),
                ],
              ),
          ],
        ],
      ),
    ],
  );
}

List<GoRoute> wuduAdventureRoutes(
  WuduDiscovery discovery, {
  required bool playtest,
  W05Content? partsReview,
}) {
  final mapPath = playtest ? '/worship' : worshipMapPath;
  final discoveryPath = playtest ? '$mapPath/w06' : '/preview/adventure/w06';
  final challengePath = '$discoveryPath/challenge';
  final treasurePath = playtest ? '$mapPath/treasures' : worshipTreasuresPath;
  String missionRoutePath(String location) =>
      location.substring(playtest ? mapPath.length + 1 : '/preview/'.length);

  final missionRoutes = [
    if (playtest && partsReview != null)
      GoRoute(
        path: 'w05',
        builder: (context, _) =>
            W05Mission(content: partsReview, onExit: () => context.go(mapPath)),
      ),
    GoRoute(
      path: missionRoutePath(treasurePath),
      builder: (context, _) => WuduTreasures(
        waterReminder: discovery.waterReminder,
        onExit: () => context.go(mapPath),
      ),
    ),
    GoRoute(
      path: missionRoutePath(discoveryPath),
      builder: (context, _) => WuduPreview(
        discovery: discovery,
        onExit: () => context.go(mapPath),
        onChallenge: () => context.go(challengePath, extra: true),
      ),
    ),
    GoRoute(
      path: missionRoutePath(challengePath),
      builder: (context, state) => WuduChallenge(
        discovery: discovery,
        onExit: () => context.go(mapPath),
        onTreasure: () => context.go(treasurePath),
        replayCompletedOnEntry: state.extra == true,
      ),
    ),
  ];
  return [
    GoRoute(
      path: mapPath.substring((playtest ? '/' : '/preview/').length),
      builder: (context, _) => WorshipAdventureMap(
        onExit: () => context.go(playtest ? '/' : '/preview'),
        exitLabel: playtest ? 'إلى خريطة العوالم' : 'العودة إلى المعاينة',
        onTreasures: () => context.go(treasurePath),
        onPartsReview: playtest && partsReview != null
            ? () => context.go('$mapPath/w05')
            : null,
        onDiscovery: () => context.go(discoveryPath),
        onChallenge: () => context.go(challengePath, extra: true),
      ),
      routes: playtest ? missionRoutes : [],
    ),
    if (!playtest) ...missionRoutes,
  ];
}
