import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:noor/adventure/adventure_routes.dart';
import 'package:noor/adventure/decision_art.dart';
import 'package:noor/adventure/decision_content.dart';
import 'package:noor/adventure/decision_mission.dart';
import 'package:noor/adventure/local_world_map.dart';
import 'package:noor/adventure/s11_content.dart';
import 'package:noor/adventure/s11_journey.dart';
import 'package:noor/adventure/w05_content.dart';
import 'package:noor/adventure/w05_mission.dart';
import 'package:noor/adventure/world_explorer.dart';
import 'package:noor/adventure/worship_adventure_map.dart';
import 'package:noor/adventure/wudu_discovery.dart';
import 'package:noor/adventure/wudu_treasure.dart';
import 'package:noor/app/noor_app.dart';
import 'package:noor/audio/speech_service.dart';
import 'package:noor/challenges/arrangement.dart';
import 'package:noor/challenges/game_session.dart';
import 'package:noor/challenges/game_store.dart';
import 'package:noor/challenges/scored_question.dart';
import 'package:noor/content/curriculum.dart';
import 'package:noor/content/packs/bundled_catalog.dart';
import 'package:noor/content/packs/catalog.dart';
import 'package:noor/content/packs/pack_document.dart';
import 'package:noor/home/adult_review_screen.dart';
import 'package:noor/home/noor_lantern.dart';
import 'package:noor/progress/lesson_progress.dart';
import 'package:noor/progress/progress_store.dart';
import 'package:noor/progress/reward_progress.dart';
import 'package:noor/progress/reward_store.dart';
import 'package:noor/settings/settings_controller.dart';
import 'package:noor/settings/settings_store.dart';

import 'progress_test_support.dart';

final _explorer = find.byType(WorldExplorer);
final _worship = find.bySemanticsLabel(WorldId.ibadah.title);
final _backToExplorer = find.byTooltip('إلى خريطة العوالم');
final _map = find.byType(WorshipAdventureMap);
final _localMap = find.byType(LocalWorldMap);
final _fountain = find.bySemanticsLabel('نافورة الوضوء');
final _treasures = find.byTooltip('كنوزي');
final _next = find.text('هيا نكمل');
final _toChallenge = find.text('جرّب التحدّي');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late IntegratedCatalog catalog;

  setUpAll(() async => catalog = (await loadBundledCatalog(rootBundle))!);

  testWidgets('playtest opens the explorer, isolates routes and fails closed', (
    tester,
  ) async {
    final storage = _PlaytestStorage();
    tester.platformDispatcher.defaultRouteNameTestValue =
        '/worship/w06/challenge';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    final router = await _launch(tester, catalog, storage);
    expect(_explorer, findsOneWidget);
    expect(_map, findsNothing);
    expect(find.byTooltip('كتم الصوت'), findsOneWidget);
    expect(find.text('ابدأ الوضوء'), findsOneWidget);
    expect(Directionality.of(tester.element(_worship)), TextDirection.rtl);
    await _tap(tester, _worship);
    expect(_map, findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/worship');
    expect(find.text('ابدأ هنا'), findsOneWidget);
    await _tap(tester, _backToExplorer);
    expect(_explorer, findsOneWidget);

    await _tap(tester, _worship);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_explorer, findsOneWidget);

    for (final path in [
      '/preview',
      '/settings',
      '/parent',
      '/review',
      '/adult-review',
      '/worlds/ibadah',
      '/worship/w05',
      '/seerah/s11',
      '/iman/i03',
      '/exemplars/p10',
    ]) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(_explorer, findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, '/');
    }

    final releaseRouter = createNoorRouter(
      initialLocation: '/',
      enablePreview: false,
      catalog: catalog,
    );
    addTearDown(releaseRouter.dispose);
    await _restart(tester, catalog, storage, router: releaseRouter);
    for (final path in [
      '/worship',
      '/worship/w05',
      '/seerah/s11',
      '/iman/i03',
      '/exemplars/p10',
      '/iman',
      '/seerah',
      '/exemplars',
    ]) {
      releaseRouter.go(path);
      await tester.pumpAndSettle();
      expect(releaseRouter.routeInformationProvider.value.uri.path, '/');
      expect(_explorer, findsNothing);
      expect(_map, findsNothing);
      expect(_localMap, findsNothing);
    }

    final withoutCatalog = await _restart(tester, null, storage);
    withoutCatalog.go('/seerah');
    await tester.pumpAndSettle();
    expect(withoutCatalog.routeInformationProvider.value.uri.path, '/');
    expect(_localMap, findsNothing);
    expect(_explorer, findsNothing);
    expect(_map, findsNothing);
    expect(find.text('مغامرة الوضوء غير متاحة الآن.'), findsOneWidget);
    expect(storage.games.sessions, isEmpty);
    expect(storage.progress.value.records, isEmpty);
  });

  testWidgets(
    'large-text explorer and local maps stay accessible on phones and tablets',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      tester.view.physicalSize = const Size(390, 844);
      final storage = _PlaytestStorage();
      final router = await _launch(tester, catalog, storage);
      const maps = {
        WorldId.iman: ['مرصد الجبل', 'حديقة الندى', 'جسر الوادي'],
        WorldId.seerah: ['ممرّ الصخور', 'مفترق الدروب', 'عين الماء'],
        WorldId.exemplars: ['البستان', 'المكتبة', 'ركن اللفائف'],
      };
      for (final size in [
        const Size(320, 640),
        const Size(390, 844),
        const Size(800, 1280),
        const Size(1024, 768),
        const Size(844, 390),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        expect(find.byType(NoorLantern), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(NoorReaction),
            matching: find.byType(AnimatedBuilder),
          ),
          findsNothing,
        );
        for (final world in WorldId.values) {
          final landmark = find.bySemanticsLabel(world.title);
          await tester.ensureVisible(landmark);
          await tester.pumpAndSettle();
          expect(
            tester.getSize(landmark).shortestSide,
            greaterThanOrEqualTo(48),
          );
          expect(landmark.hitTestable(), findsOneWidget);
          expect(
            tester.getSemantics(landmark).getSemanticsData().value,
            world == WorldId.ibadah ? 'ابدأ الوضوء' : 'استكشف',
          );
        }
        for (final MapEntry(key: world, value: labels) in maps.entries) {
          await _tap(tester, find.bySemanticsLabel(world.title));
          expect(tester.widget<LocalWorldMap>(_localMap).world, world);
          expect(
            router.routeInformationProvider.value.uri.path,
            '/${world.id}',
          );
          expect(_explorer, findsNothing);
          expect(_map, findsNothing);
          expect(find.text('غير متاح بعد'), findsNWidgets(3));
          expect(
            tester.getSize(_backToExplorer).shortestSide,
            greaterThanOrEqualTo(48),
          );
          expect(find.byType(NoorLantern), findsOneWidget);
          expect(
            find.descendant(
              of: find.byType(NoorReaction),
              matching: find.byType(AnimatedBuilder),
            ),
            findsNothing,
          );
          for (final label in labels) {
            final landmark = find.bySemanticsLabel(label);
            await tester.ensureVisible(landmark);
            await tester.pumpAndSettle();
            expect(
              tester.getSize(landmark).shortestSide,
              greaterThanOrEqualTo(48),
            );
            expect(
              tester.getSemantics(landmark).getSemanticsData().value,
              'غير متاح بعد',
            );
            await _tap(tester, landmark);
            expect(find.text('المهمّة غير متاحة بعد.'), findsOneWidget);
            expect(
              router.routeInformationProvider.value.uri.path,
              '/${world.id}',
            );
            await _tap(tester, find.text('إلى الخريطة'));
          }
          if (world == WorldId.seerah) {
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
          } else {
            await _tap(tester, _backToExplorer);
          }
          expect(_explorer, findsOneWidget);
          expect(router.routeInformationProvider.value.uri.path, '/');
        }
        expect(tester.takeException(), isNull);
      }
      // A short landscape viewport scrolls. Returning restores its position.
      final scrollPosition = tester
          .state<ScrollableState>(
            find.descendant(of: _explorer, matching: find.byType(Scrollable)),
          )
          .position;
      scrollPosition.jumpTo(110);
      await tester.pumpAndSettle();
      expect(_worship.hitTestable(), findsOneWidget);
      await tester.tap(_worship);
      await tester.pumpAndSettle();
      await _tap(tester, _backToExplorer);
      expect(scrollPosition.pixels, 110);
      router.go('/iman/mission');
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/');
      expect(storage.games.sessions, isEmpty);
      expect(storage.progress.value.records, isEmpty);
      expect(storage.progress.approved.records, isEmpty);
    },
  );

  testWidgets('W05 requires adult confirmation and exact W05 bindings', (
    tester,
  ) async {
    final storage = _PlaytestStorage(mission: W05Content.progressId);
    final router = await _launch(tester, catalog, storage, adultReview: true);
    expect(find.byType(AdultReviewScreen), findsOneWidget);
    router.go('/worship/w05');
    await tester.pumpAndSettle();
    expect(find.byType(AdultReviewScreen), findsOneWidget);
    expect(find.byType(W05Mission), findsNothing);
    await _tap(tester, _adultConfirmation);

    router.go('/adult-review');
    await tester.pumpAndSettle();
    router.go('/worship/w05');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/adult-review');
    expect(storage.games.sessions, isEmpty);

    // A separately valid revision of an approved record still needs review
    // for this exact illustrated binding.
    final changed = (await tester.runAsync(
      () => _changedCatalog(catalog, 'ibadah', 'W05.K1'),
    ))!;
    expect(W05Content.fromApproved(changed), isNull);
    final changedRouter = await _restart(
      tester,
      changed,
      storage,
      adultReview: true,
    );
    await _tap(tester, _adultConfirmation);
    await _tap(tester, _worship);
    await _tap(tester, _arcade);
    expect(find.text('رواق الفوانيس · غير متاح في المعاينة'), findsOneWidget);
    changedRouter.go('/worship/w05');
    await tester.pumpAndSettle();
    expect(find.byType(W05Mission), findsNothing);
    expect(storage.games.sessions, isEmpty);
  });

  testWidgets(
    'W05 discovers parts, then saves assisted and independent sorts',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1024, 640);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final storage = _PlaytestStorage(mission: W05Content.progressId);
      await _launch(tester, catalog, storage, adultReview: true);
      await _enterW05(tester);
      final content = W05Content.fromApproved(catalog)!;
      final sorting = content.sorting;
      final wash = find.bySemanticsLabel('الغسل');
      final wipe = find.bySemanticsLabel('المسح');
      final start = find.text('إلى تحدّي الفرز');
      final face = find.bySemanticsLabel(W05Part.face.label);
      final head = find.bySemanticsLabel(W05Part.head.label);
      expect(find.byType(W05Mission), findsOneWidget);
      expect(start, findsNothing);
      expect(tester.getSize(wash).shortestSide, greaterThanOrEqualTo(48));
      await _tap(tester, face);
      await _tap(tester, wipe);
      expect(find.text('جرّب الأداة المضيئة.'), findsOneWidget);
      expect(start, findsNothing);
      await _dragBetween(tester, wash, face);
      expect(find.text(content.notes[W05Part.face]!), findsOneWidget);
      await _tap(tester, wipe);
      await _tap(tester, head);
      for (final part in [W05Part.feet, W05Part.arms]) {
        final tile = find.bySemanticsLabel(part.label);
        await _tap(tester, tile);
        await _tap(tester, wash);
        expect(find.text(content.boundaries[part]!), findsOneWidget);
      }
      expect(storage.progress.value.records, isEmpty);
      expect(storage.games.sessions, isEmpty);
      await _tap(tester, start);
      final check = find.widgetWithText(FilledButton, 'تحقّق');
      final trio = find.bySemanticsLabel(sorting.targets.last.label);
      expect(tester.widget<FilledButton>(check).onPressed, isNull);
      expect(find.text(sorting.prompt), findsOneWidget);
      for (var attempt = 0; attempt < 2; attempt++) {
        await _tap(tester, wash);
        await _tap(tester, head);
        await _tap(tester, wipe);
        await _tap(tester, trio);
        await _tap(tester, check);
        expect(storage.games.current.feedback?.correct, isFalse);
        expect(storage.games.current.feedback?.assisted, isFalse);
        await _tap(tester, find.text('جرّب مجددًا'));
      }
      expect(storage.games.current.assistedOrder, sorting.correctOrder);
      final saved = storage.games.current;
      await _tap(tester, wash);
      await _tap(tester, head);
      expect(find.text('ابحث عن الأداة المضيئة.'), findsOneWidget);
      await _dragBetween(tester, wipe, head);
      await _tap(tester, wash);
      await _tap(tester, trio);
      await _tap(tester, check);
      expect(storage.games.current.feedback?.assisted, isTrue);
      expect(storage.progress.value.records, isEmpty);
      await _tap(tester, find.text('إنهاء التحدّي'));
      expect(find.text('أكملتها مع نور!'), findsOneWidget);
      expect(storage.games.rewards().independentCompletions, isEmpty);
      expect(storage.games.rewards().xp, 10);
      await _tap(tester, find.text('إلى الخريطة'));
      expect(find.text('أكملتها مع نور'), findsOneWidget);

      tester.view.physicalSize = const Size(390, 844);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _restart(tester, catalog, storage, adultReview: true);
      await _enterW05(tester);
      await _tap(tester, start);
      expect(storage.games.current.id, saved.id);
      expect(storage.games.current.optionOrder, saved.optionOrder);
      expect(find.text('أكملتها مع نور!'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(NoorReaction),
          matching: find.byType(AnimatedBuilder),
        ),
        findsNothing,
      );
      await _tap(tester, find.text('أعد التحدّي'));
      expect(storage.games.current.id, isNot(saved.id));
      await _tap(tester, wipe);
      await _tap(tester, head);
      await _tap(tester, wash);
      await _tap(tester, trio);
      await _tap(tester, check);
      expect(storage.games.current.feedback?.knowledgeIds, [
        'W05.K1',
        'W05.K2',
        'W05.K3',
      ]);
      expect(storage.games.current.feedback?.assisted, isFalse);
      await _tap(tester, find.text('إنهاء التحدّي'));
      expect(storage.games.rewards().independentCompletions, {
        W05Content.progressId,
      });
      expect(storage.games.rewards().xp, 10);
      expect(storage.games.sessions, hasLength(2));
      expect(storage.progress.value.records.keys, [W05Content.progressId]);
      expect(storage.progress.approved.records, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('S11 needs adult confirmation and the exact story foundation', (
    tester,
  ) async {
    final storage = _PlaytestStorage(
      mission: S11Content.progressId,
      world: WorldId.seerah,
    );
    final router = await _launch(tester, catalog, storage, adultReview: true);
    router.go('/seerah/s11');
    await tester.pumpAndSettle();
    expect(find.byType(AdultReviewScreen), findsOneWidget);
    expect(find.byType(S11Journey), findsNothing);
    expect(storage.games.sessions, isEmpty);
    await _tap(tester, _adultConfirmation);
    final changed = (await tester.runAsync(
      () => _changedCatalog(catalog, 'seerah', 'S11.K3'),
    ))!;
    expect(S11Content.fromApproved(changed), isNull);
    final changedRouter = await _restart(
      tester,
      changed,
      storage,
      adultReview: true,
    );
    await _tap(tester, _adultConfirmation);
    await _tap(tester, find.bySemanticsLabel(WorldId.seerah.title));
    await _tap(tester, find.bySemanticsLabel('عين الماء'));
    expect(find.text('المهمّة غير متاحة بعد.'), findsOneWidget);
    changedRouter.go('/seerah/s11');
    await tester.pumpAndSettle();
    expect(find.byType(S11Journey), findsNothing);
    expect(storage.progress.value.records, isEmpty);
  });

  testWidgets(
    'S11 discovers in any order and restores assisted and independent rounds',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1024, 640);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final storage = _PlaytestStorage(
        mission: S11Content.progressId,
        world: WorldId.seerah,
      );
      final content = S11Content.fromApproved(catalog)!;
      final definition = content.matching;
      final start = find.widgetWithText(FilledButton, 'صِل المعاني');
      final check = find.widgetWithText(FilledButton, 'تحقّق');
      final targets = definition.targets
          .map((item) => find.bySemanticsLabel(item.label))
          .toList();
      final strips = definition.items
          .map((item) => find.bySemanticsLabel(item.label))
          .toList();

      Future<void> enter() async {
        await _tap(tester, _adultConfirmation);
        await _tap(tester, find.bySemanticsLabel(WorldId.seerah.title));
        await _tap(tester, find.bySemanticsLabel('عين الماء'));
        expect(find.byType(S11Journey), findsOneWidget);
        expect(find.textContaining('مشهد تخيّلي'), findsOneWidget);
      }

      Future<void> discover() async {
        const labels = ['لوح الدرب', 'الباب المفتوح', 'حلقتا الوصل'];
        for (final i in [2, 0, 1]) {
          final object = find.bySemanticsLabel(labels[i]);
          expect(tester.getSize(object).shortestSide, greaterThanOrEqualTo(48));
          await _tap(tester, object);
          expect(find.text(content.fragments[i]), findsOneWidget);
        }
        await _tap(tester, start);
      }

      Future<void> connect(Finder strip, Finder target) async {
        await _tap(tester, strip);
        await _tap(tester, target);
      }

      await _launch(tester, catalog, storage, adultReview: true);
      await enter();
      expect(start, findsNothing);
      expect(storage.games.sessions, isEmpty);
      await discover();
      expect(find.text(definition.prompt), findsOneWidget);
      expect(tester.widget<FilledButton>(check).onPressed, isNull);
      await connect(strips[1], targets[0]);
      await connect(strips[0], targets[1]);
      await _tap(tester, check);
      final first = storage.games.current;
      expect(first.feedback?.correct, isFalse);
      expect(first.feedback?.assisted, isFalse);
      expect(first.feedback?.knowledgeIds, ['S11.K1', 'S11.K2']);

      await _restart(tester, catalog, storage, adultReview: true);
      await enter();
      await discover();
      expect(storage.games.current.id, first.id);
      expect(storage.games.current.optionOrder, first.optionOrder);
      await _tap(tester, find.text('جرّب مجددًا'));
      await connect(strips[1], targets[0]);
      await connect(strips[0], targets[1]);
      await _tap(tester, check);
      await _tap(tester, find.text('جرّب مجددًا'));
      expect(storage.games.current.assistedOrder, definition.correctOrder);
      await connect(strips[1], targets[0]);
      expect(find.text('ابحث عن الرقعة المضيئة.'), findsOneWidget);
      await _dragBetween(tester, strips[0], targets[0]);
      await connect(strips[1], targets[1]);
      await _tap(tester, check);
      expect(storage.games.current.feedback?.assisted, isTrue);
      expect(storage.progress.value.records, isEmpty);
      await _tap(tester, find.text('إنهاء التحدّي'));
      expect(storage.games.rewards().xp, 10);
      expect(storage.games.rewards().independentCompletions, isEmpty);
      await _tap(tester, find.text('إلى الخريطة'));
      expect(find.text('أكملتها مع نور'), findsOneWidget);

      tester.view.physicalSize = const Size(390, 844);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.bySemanticsLabel('عين الماء'));
      await _tap(tester, start);
      expect(find.text('وصلتها مع نور!'), findsOneWidget);
      await _tap(tester, find.text('أعد التحدّي'));
      expect(storage.games.current.id, isNot(first.id));
      expect(
        find.descendant(
          of: find.byType(NoorReaction),
          matching: find.byType(AnimatedBuilder),
        ),
        findsNothing,
      );
      await connect(strips[0], targets[0]);
      await connect(strips[1], targets[1]);
      await _tap(tester, check);
      expect(storage.games.current.feedback?.assisted, isFalse);
      await _tap(tester, find.text('إنهاء التحدّي'));
      expect(storage.games.rewards().independentCompletions, {
        S11Content.progressId,
      });
      expect(storage.games.rewards().xp, 10);
      expect(storage.games.sessions, hasLength(2));
      expect(storage.progress.value.records.keys, [S11Content.progressId]);
      expect(storage.progress.approved.records, isEmpty);
      await _tap(tester, find.text('إلى الخريطة'));
      expect(find.text('أكملتها بنفسك'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('I03 and P10 require adult confirmation and exact foundations', (
    tester,
  ) async {
    final storage = _PlaytestStorage();
    final router = await _launch(tester, catalog, storage, adultReview: true);
    for (final path in ['/iman/i03', '/exemplars/p10']) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(find.byType(AdultReviewScreen), findsOneWidget);
      expect(find.byType(DecisionMission), findsNothing);
    }
    for (final (world, record, path, landmark) in [
      (WorldId.iman, 'I03.E01', '/iman/i03', 'حديقة الندى'),
      (WorldId.exemplars, 'P10.K3', '/exemplars/p10', 'المكتبة'),
    ]) {
      final changed = (await tester.runAsync(
        () => _changedCatalog(catalog, world.id, record),
      ))!;
      expect(DecisionContent.fromApproved(changed, world), isNull);
      final other = await _restart(tester, changed, storage, adultReview: true);
      await _tap(tester, _adultConfirmation);
      await _tap(tester, find.bySemanticsLabel(world.title));
      await _tap(tester, find.bySemanticsLabel(landmark));
      expect(find.text('المهمّة غير متاحة بعد.'), findsOneWidget);
      other.go(path);
      await tester.pumpAndSettle();
      expect(find.byType(DecisionMission), findsNothing);
      expect(storage.games.sessions, isEmpty);
    }
  });

  testWidgets(
    'I03 shows ordinary help and restores an assisted round and independent replay',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1024, 680);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final content = DecisionContent.fromApproved(catalog, WorldId.iman)!;
      final storage = _PlaytestStorage(
        mission: content.progressId,
        world: content.world,
      );
      await _launch(tester, catalog, storage, adultReview: true);
      await _enterDecision(tester, content, 'حديقة الندى');
      final movement = find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            widget.painter is DecisionArt &&
            (widget.painter! as DecisionArt).move == 1,
      );
      final firstGuide = content.guide.first;
      await _tap(tester, find.text(firstGuide.options.last.label));
      expect(find.text('فكّر في اختيارٍ آخر.'), findsOneWidget);
      expect(movement, findsNothing);
      await _completeDecisionGuide(tester, content);
      final firstQuestion = storage.games.current.current! as ScoredQuestion;
      final other = firstQuestion.options.firstWhere(
        (option) => option.id != firstQuestion.correctOptionId,
      );
      await _tap(tester, find.text(other.label));
      final first = storage.games.current;
      expect(first.feedback?.correct, isFalse);
      expect(first.feedback?.assisted, isFalse);
      await _restart(tester, catalog, storage, adultReview: true);
      await _enterDecision(tester, content, 'حديقة الندى');
      await _completeDecisionGuide(tester, content);
      expect(storage.games.current.id, first.id);
      expect(storage.games.current.optionOrder, first.optionOrder);
      expect(find.text('سنعود إلى هذا الاختيار.'), findsOneWidget);
      await _tap(tester, find.text('هيا نكمل'));
      for (var i = 0; i < 2; i++) {
        expect(storage.games.current.usesAssistance, isFalse);
        await _answerDecision(tester, storage.games.current);
        await _tap(tester, find.text('هيا نكمل'));
      }
      expect(storage.games.current.current?.id, firstQuestion.id);
      expect(storage.games.current.usesAssistance, isFalse);
      await _tap(tester, find.text(other.label));
      await _tap(tester, find.text('هيا نكمل'));
      expect(storage.games.current.usesAssistance, isTrue);
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, other.label),
            )
            .onPressed,
        isNull,
      );
      await _answerDecision(tester, storage.games.current);
      expect(storage.games.current.feedback?.assisted, isTrue);
      await _tap(tester, find.text('إنهاء التحدّي'));
      expect(storage.games.rewards().independentCompletions, isEmpty);
      expect(storage.games.rewards().xp, 10);
      await _tap(tester, find.text('إلى الخريطة'));
      expect(find.text('أكملتها مع نور'), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('حديقة الندى'));
      await _tap(tester, find.text('افتح التحدّي المحفوظ'));
      await _tap(tester, find.text('أعد التحدّي'));
      for (final step in [0, 1, 2]) {
        await _answerDecision(tester, storage.games.current);
        await _tap(tester, find.text(step == 2 ? 'إنهاء التحدّي' : 'هيا نكمل'));
      }
      expect(storage.games.rewards().independentCompletions, {
        content.progressId,
      });
      expect(storage.games.rewards().xp, 10);
      expect(storage.games.sessions, hasLength(2));
      expect(storage.progress.approved.records, isEmpty);
      await _tap(tester, find.text('إلى الخريطة'));
      expect(find.text('أكملتها بنفسك'), findsOneWidget);
    },
  );

  testWidgets(
    'P10 uses approved kindness and recognition decisions at 2x reduced motion',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final content = DecisionContent.fromApproved(catalog, WorldId.exemplars)!;
      final storage = _PlaytestStorage(
        mission: content.progressId,
        world: content.world,
      );
      await _launch(tester, catalog, storage, adultReview: true);
      await _enterDecision(tester, content, 'المكتبة');
      expect(
        tester
            .widget<TweenAnimationBuilder<double>>(
              find.byType(TweenAnimationBuilder<double>),
            )
            .duration,
        Duration.zero,
      );
      expect(
        tester
            .getSize(find.widgetWithText(OutlinedButton, 'الرفق'))
            .shortestSide,
        greaterThanOrEqualTo(48),
      );
      await _completeDecisionGuide(tester, content);
      for (final (index, id) in ['P10.Q01', 'P10.Q04', 'P10.Q07'].indexed) {
        final current = storage.games.current;
        expect(current.current?.id, id);
        await _answerDecision(tester, current);
        await _tap(
          tester,
          find.text(index == 2 ? 'إنهاء التحدّي' : 'هيا نكمل'),
        );
      }
      expect(
        storage.games.current.attempts.expand((item) => item.knowledgeIds),
        ['P10.K1', 'P10.K2', 'P10.K3'],
      );
      expect(storage.progress.value.records.keys, [content.progressId]);
      expect(storage.progress.approved.records, isEmpty);
      expect(tester.takeException(), isNull);
      await _tap(tester, find.text('إلى الخريطة'));
      expect(find.text('أكملتها بنفسك'), findsOneWidget);
    },
  );

  testWidgets(
    'W06 flows from discovery through saved assisted completion to independent replay',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1024, 640);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final storage = _PlaytestStorage();
      final calls = <(String, Object?)>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(PlatformSpeech.channel, (call) async {
        calls.add((call.method, call.arguments));
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(PlatformSpeech.channel, null),
      );
      await _launch(tester, catalog, storage);

      await _tap(tester, find.byTooltip('كتم الصوت'));
      await _tap(tester, _worship);
      expect(storage.settings.preferences.effects, isFalse);
      await _tap(tester, _fountain);
      expect(_next, findsNothing);
      await _tap(tester, find.bySemanticsLabel('الكفّان'));
      expect(_next, findsNothing);
      await _tap(tester, find.bySemanticsLabel('قطرة الماء'));
      await _tap(tester, find.bySemanticsLabel('الكفّان'));
      await _tap(tester, _next);

      for (final station in [
        [WuduObject.mouth, WuduObject.nose],
        [WuduObject.face],
        [WuduObject.rightArm, WuduObject.leftArm],
        [WuduObject.head],
        [WuduObject.rightFoot, WuduObject.leftFoot],
      ]) {
        for (final object in station) {
          expect(_next, findsNothing);
          await _tap(tester, find.bySemanticsLabel(object.label));
        }
        await _tap(tester, _next);
      }

      expect(_toChallenge, findsNothing);
      await _tap(tester, find.bySemanticsLabel(WuduObject.tap.label));
      expect(storage.progress.value.records, isEmpty);
      expect(storage.games.sessions, isEmpty);
      await _tap(tester, _toChallenge);
      final match = storage.games.plan.definitions.values.single as Arrangement;
      final good = match.correctOrder;
      final wrong = good.reversed;
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'تحقّق'))
            .onPressed,
        isNull,
      );
      await _submit(tester, match, wrong);
      expect(find.text('اقتربت! جرّب ترتيبًا آخر.'), findsOneWidget);
      final firstRound = storage.games.current;
      expect(firstRound.attempts, hasLength(1));
      expect(storage.progress.value.records, isEmpty);

      tester.view.physicalSize = const Size(390, 844);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _restart(tester, catalog, storage);
      expect(find.byTooltip('تشغيل الصوت'), findsOneWidget);
      await _tap(tester, _worship);
      await _tap(tester, find.bySemanticsLabel('التحدّي'));
      expect(find.text('اقتربت! جرّب ترتيبًا آخر.'), findsOneWidget);
      expect(storage.games.current.optionOrder, firstRound.optionOrder);
      await _tap(tester, find.text('جرّب مجددًا'));
      expect(find.text('ضع القطعة المضيئة في مكانها.'), findsNothing);
      await _submit(tester, match, wrong);
      await _tap(tester, find.text('جرّب مجددًا'));
      expect(find.text('ضع القطعة المضيئة في مكانها.'), findsOneWidget);
      await _submit(tester, match, good);
      expect(find.text('أكملت الترتيب مع نور!'), findsOneWidget);
      await _tap(tester, find.text('إنهاء التحدّي'));
      expect(storage.games.current.attempts.last.assisted, isTrue);
      await _tap(tester, find.text('افتح صندوق الكنز'));

      final chest = find.bySemanticsLabel('افتح الصندوق');
      expect(tester.getSize(chest).shortestSide, greaterThanOrEqualTo(48));
      await _tap(tester, chest);
      expect(find.text('جوهرة القطرة'), findsOneWidget);
      expect(
        find.text(catalog.records['W06.K3']!.text('text').split('. ').last),
        findsOneWidget,
      );
      await _tap(tester, find.text('إلى الخريطة'));
      expect(find.text('أكملتها مع نور'), findsOneWidget);
      expect(find.byType(WuduGem), findsOneWidget);
      expect(calls, isEmpty);
      await _tap(tester, _backToExplorer);
      expect(find.text('أكملتها مع نور'), findsOneWidget);
      expect(find.byType(WuduGem), findsOneWidget);

      await _restart(tester, catalog, storage);
      expect(find.text('أكملتها مع نور'), findsOneWidget);
      expect(find.byType(WuduGem), findsOneWidget);
      await _tap(tester, _worship);
      expect(find.byType(WuduGem), findsOneWidget);
      await _tap(tester, _treasures);
      expect(find.text('جوهرة القطرة'), findsOneWidget);
      expect(chest, findsNothing);
      await _tap(tester, find.text('إلى الخريطة'));
      await _tap(tester, find.bySemanticsLabel('أعد التحدّي'));
      expect(storage.games.current.id, isNot(firstRound.id));
      await _submit(tester, match, good);
      expect(find.text('رتّبتها بنفسك! أحسنت!'), findsOneWidget);
      await _tap(tester, find.text('إنهاء التحدّي'));
      expect(find.text('افتح صندوق الكنز'), findsNothing);
      await _tap(tester, find.text('إلى الخريطة'));
      expect(find.text('أكملتها بنفسك'), findsOneWidget);
      expect(find.byType(WuduGem), findsOneWidget);
      expect(
        storage.progress.value.records.keys,
        unorderedEquals([wuduMissionProgressId, wuduTreasureId]),
      );
      expect(storage.progress.approved.records, isEmpty);
      expect(storage.games.rewards().xp, 10);
      expect(storage.games.sessions, hasLength(2));
      await _tap(tester, _backToExplorer);
      expect(find.text('أكملتها بنفسك'), findsOneWidget);
      expect(find.byType(WuduGem), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

final _adultConfirmation = find.text('أنا بالغ وأريد مراجعة المسودات');
final _arcade = find.bySemanticsLabel('رواق الفوانيس');

Future<void> _enterW05(WidgetTester tester) async {
  await _tap(tester, _adultConfirmation);
  await _tap(tester, _worship);
  await _tap(tester, _arcade);
}

Future<void> _dragBetween(WidgetTester tester, Finder from, Finder to) async {
  await tester.ensureVisible(from);
  await tester.pumpAndSettle();
  final start = tester.getCenter(from);
  final end = tester.getCenter(to);
  final gesture = await tester.startGesture(start);
  await gesture.moveBy(const Offset(0, -20));
  await tester.pump();
  await gesture.moveTo(end);
  await tester.pump();
  await gesture.up();
  await tester.pumpAndSettle();
}

Future<IntegratedCatalog> _changedCatalog(
  IntegratedCatalog catalog,
  String pack,
  String recordId,
) async {
  const base = 'assets/curriculum';
  final document = jsonDecode(
    await rootBundle.loadString('$base/packs/starter.$pack.json'),
  ) as Map<String, dynamic>;
  final knowledge = (document['records'] as List).singleWhere(
    (row) => row['id'] == recordId,
  );
  knowledge['revision'] = '2';
  final changed = PackDocument.decode(jsonEncode(document));
  final ledger = jsonDecode(
    await rootBundle.loadString('$base/approvals.json'),
  ) as Map<String, dynamic>;
  final approval = (ledger['approvals'] as List).singleWhere(
    (row) => row['recordId'] == recordId,
  );
  approval['digest'] = changed.records[recordId]!.digest;
  return const CatalogIngestor().activate([
    for (final pack in catalog.packs.values)
      pack.id == changed.id ? changed : pack,
  ], approvals: ApprovalLedger.decodeTrusted(jsonEncode(ledger)));
}

Future<void> _enterDecision(
  WidgetTester tester,
  DecisionContent content,
  String landmark,
) async {
  await _tap(tester, _adultConfirmation);
  await _tap(tester, find.bySemanticsLabel(content.world.title));
  await _tap(tester, find.bySemanticsLabel(landmark));
  expect(find.byType(DecisionMission), findsOneWidget);
  expect(find.textContaining('موقف معاصر متخيّل'), findsOneWidget);
}

Future<void> _completeDecisionGuide(
  WidgetTester tester,
  DecisionContent content,
) async {
  for (final (index, question) in content.guide.indexed) {
    expect(find.text(question.prompt), findsOneWidget);
    final answer = question.options.singleWhere(
      (option) => option.id == question.correctOptionId,
    );
    await _tap(tester, find.text(answer.label));
    expect(find.text(question.explanation), findsOneWidget);
    if (index == 0) expect(find.text('وُضع الكتاب في مكانه.'), findsOneWidget);
    await _tap(
      tester,
      find.text(
        index + 1 == content.guide.length ? 'إلى تحدّي الاختيار' : 'اختيار آخر',
      ),
    );
  }
}

Future<void> _answerDecision(WidgetTester tester, GameSession round) async {
  final question = round.current! as ScoredQuestion;
  final answer = question.options.singleWhere(
    (option) => option.id == question.correctOptionId,
  );
  await _tap(tester, find.text(answer.label));
  expect(find.text(question.explanation), findsOneWidget);
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  expect(target.hitTestable(), findsOneWidget);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _submit(
  WidgetTester tester,
  Arrangement match,
  Iterable<String> ids,
) async {
  final labels = {for (final item in match.items) item.id: item.label};
  for (final id in ids) {
    await _tap(tester, find.bySemanticsLabel(labels[id]!));
  }
  await _tap(tester, find.text('تحقّق'));
}

Future<GoRouter> _launch(
  WidgetTester tester,
  IntegratedCatalog? catalog,
  _PlaytestStorage storage, {
  GoRouter? router,
  bool adultReview = false,
}) async {
  if (router == null) {
    router = createAdventurePlaytestRouter(
      catalog: catalog,
      adultReview: adultReview,
    );
    addTearDown(router.dispose);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        gameStoreProvider.overrideWithValue(storage.games),
        progressStoreProvider.overrideWithValue(storage.progress),
        settingsStoreProvider.overrideWithValue(storage.settings),
        previewRewardsProvider.overrideWith((ref) => storage.games.rewards()),
      ],
      child: NoorApp(router: router, title: 'نور — المغامرة'),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

Future<GoRouter> _restart(
  WidgetTester tester,
  IntegratedCatalog? catalog,
  _PlaytestStorage storage, {
  GoRouter? router,
  bool adultReview = false,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  return _launch(
    tester,
    catalog,
    storage,
    router: router,
    adultReview: adultReview,
  );
}

class _PlaytestStorage {
  _PlaytestStorage({
    this.mission = wuduMissionProgressId,
    this.world = WorldId.ibadah,
  });
  final WorldId world;
  final String mission;
  final progress = MemoryProgressStore();
  final settings = _PlaytestSettings();
  late final games = _PlaytestRounds(progress, mission, world);
}

class _PlaytestRounds implements GameStore {
  _PlaytestRounds(this.progress, this.mission, this.expectedWorld);
  final WorldId expectedWorld;
  final String mission;
  final MemoryProgressStore progress;
  final sessions = <String, String>{};
  late GamePlan plan;

  GameSession get current => GameSession.restore(sessions.values.last, plan);

  @override
  Future<GameSession> open(
    ProgressScope scope,
    String lessonId,
    GameSession draft, {
    String? replayOf,
  }) async {
    expect((scope, lessonId), (ProgressScope.preview, mission));
    plan = draft.plan;
    if (sessions.isNotEmpty && (!current.finished || current.id != replayOf)) {
      return current;
    }
    final started = GameSession.start(draft.id, plan, Random(sessions.length));
    sessions[started.id] = started.encode();
    return started;
  }

  @override
  Future<void> save(
    ProgressScope scope,
    WorldId world,
    String lessonId,
    GameSession session,
  ) async {
    expect(
      (scope, world, lessonId),
      (ProgressScope.preview, expectedWorld, mission),
    );
    expect(session.revision, current.revision + 1);
    sessions[session.id] = session.encode();
    if (!session.finished) return;
    await progress.save(
      scope,
      LessonProgress(
        world: world,
        lessonId: lessonId,
        contentVersion: session.plan.contentVersion,
        stepIndex: 0,
        completed: true,
        updatedAt: session.revision,
      ),
    );
  }

  RewardProgress rewards() {
    final history = RewardHistory();
    for (final round in sessions.values) {
      history.include(mission, round);
    }
    return history.summarize();
  }
}

class _PlaytestSettings implements SettingsStore {
  AudioPreferences preferences = const AudioPreferences();

  @override
  Future<AudioPreferences> load() async => preferences;

  @override
  Future<void> save(AudioPreferences value) async => preferences = value;
}
