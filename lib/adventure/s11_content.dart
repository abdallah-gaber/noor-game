import '../challenges/arrangement.dart';
import '../challenges/game_session.dart';
import '../content/curriculum.dart';
import '../content/packs/catalog.dart';

class S11Content {
  S11Content._(this.fragments, this.matching);

  static const lessonId = 'S11';
  static const progressId = 'adventure.S11';
  static const _foundation = {
    'S11': '0f4336478a94131327cf3927c905c425adeca6f08ddf53b1c4a04b3f745fb0e2',
    'S11.K1':
        '23ac5fddb2cd32bb78dcba5141f6c783476ee156bb3bf91db992f8e80dce9e33',
    'S11.K2':
        'b641053b507347209478713853aed95a72943e8811d3d42918f1eaed661d6444',
    'S11.K3':
        'd687f81896eea2dfe2511250550d4c53ede3eae44b8fdb54b8ffb2655e1beb64',
    'S11.E01':
        '225fda0596eb94eed474a7d31166609487858835926c1e1d59604adac3c9644f',
  };
  final List<String> fragments;
  final Arrangement matching;
  late final plan = GamePlan('oasis.S11.1', [
    matching,
  ], allowAssistedRetries: true);

  static S11Content? fromApproved(IntegratedCatalog catalog) {
    if (_foundation.entries.any(
      (e) => catalog.records[e.key]?.digest != e.value,
    )) {
      return null;
    }
    final lesson = catalog.toCurriculum().lesson(WorldId.seerah, lessonId);
    final matching = lesson?.challenges
        .whereType<Arrangement>()
        .where(
          (item) =>
              item.id == 'S11.E01' && item.kind == ArrangementKind.matching,
        )
        .firstOrNull;
    if (matching == null) return null;
    return S11Content._(
      List.unmodifiable([
        for (final id in ['S11.K1', 'S11.K2', 'S11.K3'])
          catalog.records[id]!.text('text'),
      ]),
      matching,
    );
  }
}
