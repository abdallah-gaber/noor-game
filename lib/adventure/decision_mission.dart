import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../challenges/game_session.dart';
import '../challenges/game_store.dart';
import '../challenges/scored_question.dart';
import '../content/curriculum.dart';
import '../home/noor_lantern.dart';
import '../progress/lesson_progress.dart';
import '../progress/progress_store.dart';
import '../progress/reward_store.dart';
import '../review/review_store.dart';
import 'decision_art.dart';
import 'decision_content.dart';

const _paper = Color(0xFFFFEAC0);
const _green = Color(0xFF24594E);
const _sand = Color(0xFFFFCC7B);
const _scope = ProgressScope.preview;

class DecisionMission extends ConsumerStatefulWidget {
  const DecisionMission({
    super.key,
    required this.content,
    required this.onExit,
  });

  final DecisionContent content;
  final VoidCallback onExit;

  @override
  ConsumerState<DecisionMission> createState() => _DecisionMissionState();
}

class _DecisionMissionState extends ConsumerState<DecisionMission> {
  var _guideIndex = 0;
  bool? _guideCorrect;
  GameSession? _round;
  bool _assessment = false;
  bool _busy = false;
  bool _error = false;
  int _reaction = 0;

  DecisionContent get _content => widget.content;
  ScoredQuestion get _guide => _content.guide[_guideIndex];

  Future<void> _open({String? replayOf}) async {
    if (_busy) return;
    setState(() {
      _assessment = true;
      _busy = true;
      _error = false;
    });
    try {
      final random = math.Random.secure();
      final round = await ref
          .read(gameStoreProvider)
          .open(
            _scope,
            _content.progressId,
            GameSession.start(
              '${DateTime.now().microsecondsSinceEpoch}-${random.nextInt(1 << 30)}',
              _content.plan,
              random,
            ),
            replayOf: replayOf,
          );
      if (mounted) setState(() => _round = round);
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(GameSession? next) async {
    if (_busy || _error || next == null) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(gameStoreProvider)
          .save(_scope, _content.world, _content.progressId, next);
      if (!mounted) return;
      ref.invalidate(reviewHistoryFor(_scope));
      if (next.finished) {
        ref.invalidate(progressProvider(_scope));
        ref.invalidate(previewRewardsProvider);
      }
      setState(() {
        _round = next;
        _reaction++;
      });
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _chooseGuide(String answer) => setState(() {
    _guideCorrect = _guide.evaluate(answer);
    _reaction++;
  });

  void _nextGuide() {
    if (_guideIndex + 1 == _content.guide.length) {
      _open();
    } else {
      setState(() {
        _guideIndex++;
        _guideCorrect = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final garden = _content.world == WorldId.iman;
    final ink = garden ? const Color(0xFF194C51) : const Color(0xFF533B58);
    final round = _round;
    final completed =
        ref
            .watch(progressProvider(_scope))
            .asData
            ?.value
            .records[_content.progressId]
            ?.completed ==
        true;
    return Scaffold(
      backgroundColor: ink,
      body: SafeArea(
        minimum: const EdgeInsets.all(10),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1150),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'العودة إلى خريطة العالم',
                      onPressed: widget.onExit,
                      icon: const BackButtonIcon(),
                      style: IconButton.styleFrom(
                        minimumSize: const Size.square(48),
                        foregroundColor: _paper,
                      ),
                    ),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          _assessment
                              ? 'تحدّي الاختيار'
                              : garden
                              ? 'اختيار في الحديقة'
                              : 'اختيار في المكتبة',
                          style: const TextStyle(
                            color: _paper,
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, bounds) {
                      final wide = bounds.maxWidth >= 670;
                      final scene = _scene(context, wide);
                      final panel = _assessment
                          ? _assessmentPanel(round)
                          : _guidePanel(completed);
                      return SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: wide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: scene),
                                  const SizedBox(width: 12),
                                  Expanded(child: panel),
                                ],
                              )
                            : Column(
                                children: [
                                  scene,
                                  const SizedBox(height: 8),
                                  panel,
                                ],
                              ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _scene(BuildContext context, bool wide) {
    final canMove = !_assessment && _guideIndex == 0;
    final moved = canMove && _guideCorrect == true;
    return ClipRRect(
      borderRadius: BorderRadius.circular(21),
      child: SizedBox(
        width: double.infinity,
        height: wide ? 350 : 199,
        child: Stack(
          fit: StackFit.expand,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(end: moved ? 1 : 0),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 560),
              curve: Curves.easeInOutCubic,
              builder: (context, move, child) => CustomPaint(
                painter: DecisionArt(
                  _content.world,
                  showBook: canMove,
                  move: move,
                ),
              ),
            ),
            if (moved)
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  color: _green,
                  child: const Text(
                    'وُضع الكتاب في مكانه.',
                    style: TextStyle(
                      color: _paper,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _guidePanel(bool completed) {
    final correct = _guideCorrect == true;
    final visibleOptions = !correct;
    return _panel([
      _heading(
        _guide.prompt,
        detail: correct
            ? _guide.explanation
            : _guideCorrect == false
            ? 'فكّر في اختيارٍ آخر.'
            : null,
        fictional: true,
        mood: correct ? NoorMood.happy : NoorMood.curious,
      ),
      if (visibleOptions)
        for (final option in _guide.options)
          _option(option.label, onTap: () => _chooseGuide(option.id)),
      if (correct)
        _button(
          _guideIndex + 1 == _content.guide.length
              ? 'إلى تحدّي الاختيار'
              : 'اختيار آخر',
          _nextGuide,
        )
      else if (completed)
        _button('افتح التحدّي المحفوظ', _open),
    ]);
  }

  Widget _assessmentPanel(GameSession? round) {
    if (_error) {
      return _panel([
        _heading('تعذّر فتح الجولة أو حفظها.'),
        _button('أعد فتح الجولة', _open),
      ]);
    }
    if (round == null) return _panel([_heading('لحظة…')]);
    if (round.finished) {
      final helped = round.attempts.any((attempt) => attempt.assisted);
      return _panel([
        _heading(
          helped ? 'أكملتها مع نور!' : 'أكملتها بنفسك!',
          mood: NoorMood.celebrating,
        ),
        _button('أعد التحدّي', _busy ? null : () => _open(replayOf: round.id)),
        _button('إلى الخريطة', widget.onExit),
      ]);
    }
    final question = round.current! as ScoredQuestion;
    final feedback = round.feedback;
    return _panel([
      _heading(
        question.prompt,
        detail: feedback?.correct == true
            ? question.explanation
            : feedback?.correct == false
            ? 'سنعود إلى هذا الاختيار.'
            : round.usesAssistance
            ? 'اتبع الاختيار المضيء مع نور.'
            : null,
      ),
      if (feedback == null)
        for (final option in round.optionsFor(question))
          _option(
            option.label,
            lit: round.usesAssistance && option.id == question.correctOptionId,
            onTap:
                _busy ||
                    (round.usesAssistance &&
                        option.id != question.correctOptionId)
                ? null
                : () => _save(round.submit([option.id])),
          )
      else
        _button(
          round.advance()?.finished == true ? 'إنهاء التحدّي' : 'هيا نكمل',
          _busy ? null : () => _save(round.advance()),
        ),
    ]);
  }

  Widget _panel(List<Widget> children) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: _paper,
      borderRadius: BorderRadius.circular(21),
    ),
    padding: const EdgeInsets.all(10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final child in children)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: child,
          ),
      ],
    ),
  );

  Widget _heading(
    String prompt, {
    String? detail,
    bool fictional = false,
    NoorMood mood = NoorMood.curious,
  }) => Row(
    children: [
      NoorReaction(size: 60, mood: mood, trigger: _reaction),
      Expanded(
        child: Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fictional
                    ? 'مراجعة البالغين · موقف معاصر متخيّل'
                    : 'مراجعة البالغين',
                style: const TextStyle(
                  color: _green,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                prompt,
                style: const TextStyle(
                  color: _green,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (detail != null)
                Text(
                  detail,
                  style: const TextStyle(color: _green, fontSize: 17),
                ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _option(
    String label, {
    bool lit = false,
    required VoidCallback? onTap,
  }) => Semantics(
    value: lit ? 'مضيء' : null,
    child: OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 52),
        backgroundColor: lit ? _sand : const Color(0xFFFFF6DB),
        disabledForegroundColor: _green,
        foregroundColor: _green,
        side: BorderSide(color: _green, width: lit ? 3 : 1),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
      ),
      child: Text(label, textAlign: TextAlign.center),
    ),
  );

  Widget _button(String label, VoidCallback? action) => FilledButton(
    onPressed: action,
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 48),
      backgroundColor: _green,
    ),
    child: Text(label),
  );
}
