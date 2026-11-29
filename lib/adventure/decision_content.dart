import '../challenges/game_session.dart';
import '../challenges/scored_question.dart';
import '../content/curriculum.dart';
import '../content/packs/catalog.dart';

class DecisionContent {
  DecisionContent._(this.world, this.id, this.guide, this.plan);

  final WorldId world;
  final String id;
  final List<ScoredQuestion> guide;
  final GamePlan plan;

  String get progressId => 'adventure.$id';

  static DecisionContent? fromApproved(
    IntegratedCatalog catalog,
    WorldId world,
  ) {
    final (id, guide, challenge, bindings) = switch (world) {
      WorldId.iman => (
        'I03',
        ['I03.E01', 'I03.Q04'],
        ['I03.Q03', 'I03.Q06', 'I03.Q09'],
        _faith,
      ),
      WorldId.exemplars => (
        'P10',
        ['P10.Q10'],
        ['P10.Q01', 'P10.Q04', 'P10.Q07'],
        _exemplars,
      ),
      _ => throw ArgumentError.value(world, 'world'),
    };
    if (bindings.entries.any(
      (entry) => catalog.records[entry.key]?.digest != entry.value,
    )) {
      return null;
    }
    final lesson = catalog.toCurriculum().lesson(world, id);
    if (lesson == null) return null;
    final variants = {
      for (final question in lesson.challenges.whereType<ScoredQuestion>())
        question.id: question,
    };
    if ([...guide, ...challenge].any((key) => !variants.containsKey(key))) {
      return null;
    }
    return DecisionContent._(
      world,
      id,
      List.unmodifiable([for (final key in guide) variants[key]!]),
      GamePlan('decisions.$id.1', [
        for (final key in challenge) variants[key]!,
      ], allowAssistedRetries: true),
    );
  }

  static const _faith = {
    'I03': 'e9c9b9523329621cfb5c6a28ad42f16ba3392decbafc248528b73455be331618',
    'I03.K1':
        '600a3457020c96100a8f86e75c1c83341681df53837453879c2143fc0522135f',
    'I03.K2':
        '3a73dba2875f2f3aa4ed09227b2eac200f35f6911a1bb95f6aff5cd55ce2b37e',
    'I03.K3':
        '12c0cd9919087830647abaf3ad979780fb0f9bde576e808348d139e99a265d6f',
    'I03.E01':
        '9a45365293afecd89c7987506eb093b5b81a0a9f29becb9ef624316a34f7b4b0',
    'I03.Q03':
        '85060f765986f0e654e029c448355f52fc4704323d2b48fc0ce8c06e6bfe2e9d',
    'I03.Q04':
        'e215b26300c5d53b2e084ec6fa78b06588ea41aafa99a735aeefd5e08459f0d7',
    'I03.Q06':
        'f9391bcfda68cdd33ae4152bc2cdc6a3fc8f4ff54d29d5c33b028d47ccaad4d2',
    'I03.Q09':
        '92295731882d1a3009af7dd4b9a7bf9fe69b80c6893ed35fb986f135d18fcb14',
  };

  static const _exemplars = {
    'P10': 'e4ccaebe692f7428c872698fb54107ac2dfde90928c669bf715adfeb269e6481',
    'P10.K1':
        '457ea8735c12897fcb7739f20c71acb4579c67d602aa16233edf0fdeea2f339b',
    'P10.K2':
        '3a47b8a7faceea1d2d692555add1b9a3be13c5c6e30782bcb81e39a6485d5d6f',
    'P10.K3':
        '69d2ad7dad45c81b26bb269345ca7c64e5672f5689d65b592d818a857dd527de',
    'P10.Q01':
        'dfb3ae18fd0e5079885ff2f69ee5d56f85d01da7e57f862de5b986ce26999c5c',
    'P10.Q04':
        '8b56cd3874bd033a397ac3db7e7a412c3e8a8f78b379637e5d9e1b6f07a766f4',
    'P10.Q07':
        'e792dcbff932708995eacc40a64f7197f73190fbfdc20fe48c4f975333eaaea0',
    'P10.Q10':
        '22b7484e042495d9e521c98f9418cd45e0c01643f5ac27edd9cfe1cd0275ea41',
  };
}
