import '../challenges/arrangement.dart';
import '../challenges/game_session.dart';
import '../challenges/scored_question.dart';
import '../content/curriculum.dart';
import '../content/packs/catalog.dart';

enum W05Part {
  face('الوجه'),
  arms('اليدان والساعدان'),
  head('الرأس'),
  feet('القدمان');

  const W05Part(this.label);
  final String label;
}

class W05Content {
  W05Content._(this.sorting, this.notes, this.boundaries);

  static const progressId = 'adventure.W05';

  // These exact approved records are the foundation for the draft presentation.
  static const reviewed = {
    'W05': '5281bd1cf21053fda41820317b9e1855f9d9dc3bff75371866427aa16fdd18ef',
    'W05.K1':
        'd9f759ae60d4d047d870134dfe2327c6188da4c446a2bd28955339f8d76761f0',
    'W05.K2':
        'c4645cbafb6bee38de370ab2dd3f56eed2c1728be5306ff8d93cdbffe08ad62a',
    'W05.K3':
        '582eb6dde1e16e14397d98c295fca9a4c8ec0dfbad09a6309b590d6b73516ba3',
    'W05.Q04':
        '590812a178d8a3edba75ea44808204dd5cc366b3922c43ba6c86fc87cceaf611',
    'W05.Q10':
        '5def9322e561175221b4251eb136d73fe74d79b89a9132de675f28933b2f0bbb',
    'W05.E01':
        'ef37fb14be29ae45abc51470cf5bb519387f0a1d8a23bf4fb02d195bbde4599a',
  };

  final Arrangement sorting;
  final Map<W05Part, String> notes;
  final Map<W05Part, String> boundaries;

  late final plan = GamePlan('arcade.W05.1', [
    sorting,
  ], allowAssistedRetries: true);

  int targetFor(W05Part part) => part == W05Part.head ? 0 : 1;
  String toolFor(W05Part part) => sorting.correctOrder[targetFor(part)];

  static W05Content? fromApproved(IntegratedCatalog catalog) {
    if (reviewed.entries.any(
      (entry) => catalog.records[entry.key]?.digest != entry.value,
    )) {
      return null;
    }
    final lesson = catalog.toCurriculum().lesson(WorldId.ibadah, 'W05');
    final sorting = lesson?.challenges
        .whereType<Arrangement>()
        .where((item) => item.id == 'W05.E01')
        .firstOrNull;
    if (sorting == null || sorting.kind != ArrangementKind.matching) {
      return null;
    }
    final questions = {
      for (final item in lesson!.challenges.whereType<ScoredQuestion>())
        item.id: item,
    };
    String boundary(String id) {
      final question = questions[id]!;
      return question.options
          .singleWhere((o) => o.id == question.correctOptionId)
          .label;
    }

    String note(String id) => catalog.records[id]!.text('text');

    return W05Content._(
      sorting,
      Map.unmodifiable({
        W05Part.face: note('W05.K1'),
        W05Part.arms: note('W05.K2'),
        W05Part.head: note('W05.K3'),
        W05Part.feet: note('W05.K3'),
      }),
      Map.unmodifiable({
        W05Part.arms: boundary('W05.Q04'),
        W05Part.feet: boundary('W05.Q10'),
      }),
    );
  }
}
