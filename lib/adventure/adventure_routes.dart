import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../content/curriculum.dart';
import '../content/packs/catalog.dart';
import 'local_world_map.dart';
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

GoRouter createAdventurePlaytestRouter({required IntegratedCatalog? catalog}) {
  final discovery = catalog == null
      ? null
      : approvedWudu(catalog, catalog.toCurriculum());
  return GoRouter(
    initialLocation: '/',
    overridePlatformDefaultLocation: true,
    onException: (_, _, router) => router.go('/'),
    routes: [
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
            ...wuduAdventureRoutes(discovery, playtest: true),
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
                  );
                  return MediaQuery.disableAnimationsOf(context)
                      ? NoTransitionPage(key: state.pageKey, child: map)
                      : MaterialPage(key: state.pageKey, child: map);
                },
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
}) {
  final mapPath = playtest ? '/worship' : worshipMapPath;
  final discoveryPath = playtest ? '$mapPath/w06' : '/preview/adventure/w06';
  final challengePath = '$discoveryPath/challenge';
  final treasurePath = playtest ? '$mapPath/treasures' : worshipTreasuresPath;
  String missionRoutePath(String location) =>
      location.substring(playtest ? mapPath.length + 1 : '/preview/'.length);

  final missionRoutes = [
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
        onDiscovery: () => context.go(discoveryPath),
        onChallenge: () => context.go(challengePath, extra: true),
      ),
      routes: playtest ? missionRoutes : [],
    ),
    if (!playtest) ...missionRoutes,
  ];
}
