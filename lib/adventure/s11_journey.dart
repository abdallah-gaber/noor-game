import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../challenges/game_session.dart';
import '../challenges/game_store.dart';
import '../content/curriculum.dart';
import '../home/noor_lantern.dart';
import '../progress/lesson_progress.dart';
import '../progress/progress_store.dart';
import '../progress/reward_store.dart';
import '../review/review_store.dart';
import 'local_world_art.dart';
import 's11_content.dart';
import 's11_oasis_art.dart';

const _ink = Color(0xFF593B30);
const _paper = Color(0xFFFFEBBF);
const _gold = Color(0xFFFFCF7C);
const _green = Color(0xFF346B58);
const _scope = ProgressScope.preview;

class S11Journey extends ConsumerStatefulWidget {
  const S11Journey({super.key, required this.content, required this.onExit});

  final S11Content content;
  final VoidCallback onExit;

  @override
  ConsumerState<S11Journey> createState() => _S11JourneyState();
}

class _S11JourneyState extends ConsumerState<S11Journey> {
  final _found = <StoryObject>{};
  final _pairs = <int, String>{};
  StoryObject? _topic;
  String? _selected;
  GameSession? _round;
  bool _assessment = false;
  bool _busy = false;
  bool _error = false;
  bool _nudge = false;
  int _reaction = 0;

  bool get _editable =>
      !_busy && !_error && _round?.current != null && _round?.feedback == null;

  Future<void> _open({String? replayOf}) async {
    if (_busy) return;
    setState(() {
      _assessment = true;
      _busy = true;
      _error = false;
    });
    try {
      final random = math.Random.secure();
      final session = await ref
          .read(gameStoreProvider)
          .open(
            _scope,
            S11Content.progressId,
            GameSession.start(
              '${DateTime.now().microsecondsSinceEpoch}-${random.nextInt(1 << 30)}',
              widget.content.plan,
              random,
            ),
            replayOf: replayOf,
          );
      if (mounted) setState(() => _show(session));
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _show(GameSession round) {
    _round = round;
    _selected = null;
    _nudge = false;
    _pairs.clear();
    final attempt = round.finished ? round.attempts.last : round.feedback;
    if (attempt != null) _pairs.addEntries(attempt.answer.asMap().entries);
    _reaction++;
  }

  Future<void> _save(GameSession? next) async {
    if (_busy || _error || next == null) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(gameStoreProvider)
          .save(_scope, WorldId.seerah, S11Content.progressId, next);
      if (!mounted) return;
      ref.invalidate(reviewHistoryFor(_scope));
      if (next.finished) {
        ref.invalidate(progressProvider(_scope));
        ref.invalidate(previewRewardsProvider);
      }
      setState(() => _show(next));
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _connect(int plaque, String strip) {
    if (!_editable) return;
    final assisted = _round?.assistedOrder;
    if (assisted != null && assisted[plaque] != strip) {
      setState(() => _nudge = true);
      return;
    }
    setState(() {
      _pairs.removeWhere((_, id) => id == strip);
      _pairs[plaque] = strip;
      _selected = null;
      _nudge = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final round = _round;
    final attempt = round?.finished == true
        ? round!.attempts.last
        : round?.feedback;
    final journey = ref.watch(progressProvider(_scope)).asData?.value;
    final completed =
        journey?.records[S11Content.progressId]?.completed == true;
    final definition = widget.content.matching;
    final topic = _topic;
    final caption = _error
        ? 'تعذّر فتح الجولة أو حفظها.'
        : !_assessment
        ? topic == null
              ? 'المس رمزًا لتكتشف جزءًا من الحكاية.'
              : widget.content.fragments[topic.index]
        : switch (attempt?.correct) {
            true => attempt!.assisted ? 'وصلتها مع نور!' : 'وصلتها بنفسك!',
            false => 'جرّب وصل الرقعتين مرة أخرى.',
            null when _nudge => 'ابحث عن الرقعة المضيئة.',
            null when round?.usesAssistance == true => 'اتبع الضوء يا صديقي.',
            null => definition.prompt,
          };
    return Scaffold(
      backgroundColor: _ink,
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
                      tooltip: 'العودة إلى خريطة السيرة',
                      onPressed: widget.onExit,
                      style: IconButton.styleFrom(
                        minimumSize: const Size.square(48),
                        foregroundColor: _paper,
                      ),
                      icon: const BackButtonIcon(),
                    ),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          _assessment ? 'صِل المعاني' : 'حكاية عند عين الماء',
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
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(23),
                    child: LayoutBuilder(
                      builder: (context, bounds) => Stack(
                        fit: StackFit.expand,
                        children: [
                          RepaintBoundary(
                            child: CustomPaint(
                              painter: LocalWorldLandscape(WorldId.seerah, [
                                Offset(
                                  bounds.maxWidth * .09,
                                  bounds.maxHeight * .93,
                                ),
                                Offset(
                                  bounds.maxWidth * .80,
                                  bounds.maxHeight * .41,
                                ),
                              ]),
                            ),
                          ),
                          SingleChildScrollView(
                            padding: const EdgeInsets.all(12),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: math.max(0, bounds.maxHeight - 24),
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _caption(
                                    caption,
                                    attempt,
                                    attempt?.correct == true
                                        ? definition.explanation
                                        : null,
                                  ),
                                  const SizedBox(height: 10),
                                  if (!_assessment) ...[
                                    _discover(),
                                    if (completed ||
                                        _found.length ==
                                            StoryObject.values.length)
                                      _button('صِل المعاني', _open),
                                  ] else ...[
                                    if (round != null) _board(round),
                                    const SizedBox(height: 12),
                                    if (_error)
                                      _button('أعد فتح الجولة', _open)
                                    else if (round?.finished == true)
                                      Wrap(
                                        alignment: WrapAlignment.center,
                                        spacing: 8,
                                        children: [
                                          _button(
                                            'أعد التحدّي',
                                            _busy
                                                ? null
                                                : () => _open(
                                                    replayOf: round!.id,
                                                  ),
                                          ),
                                          _button('إلى الخريطة', widget.onExit),
                                        ],
                                      )
                                    else if (attempt != null)
                                      _button(
                                        attempt.correct == true
                                            ? 'إنهاء التحدّي'
                                            : 'جرّب مجددًا',
                                        _busy
                                            ? null
                                            : () => _save(round!.advance()),
                                      )
                                    else if (_editable)
                                      _button(
                                        'تحقّق',
                                        _pairs.length !=
                                                definition.targets.length
                                            ? null
                                            : () => _save(
                                                round!.submit([
                                                  for (
                                                    var i = 0;
                                                    i <
                                                        definition
                                                            .targets
                                                            .length;
                                                    i++
                                                  )
                                                    _pairs[i]!,
                                                ]),
                                              ),
                                      ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _caption(String caption, GameAttempt? attempt, String? explanation) =>
      Container(
        constraints: const BoxConstraints(maxWidth: 650),
        padding: const EdgeInsetsDirectional.fromSTEB(4, 6, 14, 6),
        decoration: _sign(_paper),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            NoorReaction(
              size: 64,
              mood: attempt?.correct == true
                  ? NoorMood.celebrating
                  : NoorMood.curious,
              trigger: _reaction,
            ),
            Flexible(
              child: Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'مراجعة البالغين · مشهد تخيّلي',
                      style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      caption,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (explanation != null)
                      Text(
                        explanation,
                        style: const TextStyle(color: _ink, fontSize: 17),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  Widget _discover() => LayoutBuilder(
    builder: (context, bounds) {
      final wide = bounds.maxWidth >= 620;
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final height = (wide ? 284.0 : 348.0) + math.max(0.0, scale - 1) * 88;
      final centers = wide
          ? const [Offset(.79, .31), Offset(.23, .42), Offset(.51, .66)]
          : const [Offset(.73, .20), Offset(.26, .41), Offset(.68, .71)];
      final width = math.min(wide ? 157.0 : 124.0, bounds.maxWidth * .48);
      return SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned(
              left: bounds.maxWidth * (wide ? .37 : .01),
              top: height * .63,
              width: wide ? 125 : 92,
              height: wide ? 96 : 70,
              child: const IgnorePointer(
                child: CustomPaint(
                  painter: LocalLandmarkArt(LocalLandmark.oasis),
                ),
              ),
            ),
            for (final (i, object) in StoryObject.values.indexed)
              Positioned(
                width: width,
                left: bounds.maxWidth * centers[i].dx - width / 2,
                top: centers[i].dy * height - 50,
                child: Semantics(
                  button: true,
                  label: object.label,
                  selected: _topic == object,
                  value: _found.contains(object) ? 'اكتُشف' : null,
                  onTap: () => _visit(object),
                  child: ExcludeSemantics(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _visit(object),
                        borderRadius: BorderRadius.circular(16),
                        focusColor: _gold,
                        child: Column(
                          children: [
                            SizedBox(
                              width: wide ? 116 : 101,
                              height: wide ? 91 : 80,
                              child: CustomPaint(
                                painter: StoryObjectArt(
                                  object,
                                  found: _found.contains(object),
                                ),
                              ),
                            ),
                            _plaque(object.label, lit: _topic == object),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );

  void _visit(StoryObject object) => setState(() {
    _topic = object;
    _found.add(object);
    _reaction++;
  });

  Widget _board(GameSession round) {
    final matching = widget.content.matching;
    final labels = {
      for (final option in matching.items) option.id: option.label,
    };
    final help = round.assistedOrder;
    final next = matching.targets
        .asMap()
        .keys
        .where((i) => !_pairs.containsKey(i))
        .firstOrNull;
    final suggested = help == null || next == null ? null : help[next];
    return LayoutBuilder(
      builder: (context, bounds) {
        final width = math.min(
          305.0,
          bounds.maxWidth * (bounds.maxWidth >= 570 ? .47 : 1),
        );
        return Column(
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final (i, target) in matching.targets.indexed)
                  SizedBox(
                    width: width,
                    child: DragTarget<String>(
                      onWillAcceptWithDetails: (_) => _editable,
                      onAcceptWithDetails: (data) => _connect(i, data.data),
                      builder: (context, hovering, _) => _interactive(
                        label: target.label,
                        value: labels[_pairs[i]],
                        icon: Icons.bookmark_rounded,
                        lit:
                            hovering.isNotEmpty ||
                            (_editable && suggested != null && i == next),
                        onTap: _editable
                            ? () {
                                if (_selected case final strip?) {
                                  _connect(i, strip);
                                } else if (_pairs.containsKey(i)) {
                                  setState(() => _pairs.remove(i));
                                }
                              }
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            if (_editable) ...[
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  for (final option in round.optionsFor(matching))
                    Draggable<String>(
                      data: option.id,
                      feedback: Material(
                        type: MaterialType.transparency,
                        child: SizedBox(
                          width: width,
                          child: _plaque(
                            option.label,
                            lit: true,
                            icon: Icons.article_outlined,
                          ),
                        ),
                      ),
                      child: SizedBox(
                        width: width,
                        child: _interactive(
                          label: option.label,
                          icon: Icons.article_outlined,
                          lit: option.id == _selected || option.id == suggested,
                          value: option.id == suggested ? 'مضيئة' : null,
                          onTap: () => setState(
                            () => _selected = _selected == option.id
                                ? null
                                : option.id,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _interactive({
    required String label,
    required IconData icon,
    required bool lit,
    required String? value,
    required VoidCallback? onTap,
  }) => Semantics(
    button: onTap != null,
    label: label,
    value: value,
    onTap: onTap,
    child: ExcludeSemantics(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: _plaque(
            label,
            lit: lit,
            icon: icon,
            detail: icon == Icons.bookmark_rounded ? value : null,
          ),
        ),
      ),
    ),
  );

  Widget _plaque(
    String label, {
    required bool lit,
    IconData? icon,
    String? detail,
  }) => Container(
    constraints: const BoxConstraints(minHeight: 48),
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: _sign(lit ? _gold : _paper),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) Icon(icon, color: _green, size: 22),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _ink,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        if (detail != null)
          Text(
            detail,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _ink, fontSize: 16),
          ),
      ],
    ),
  );

  BoxDecoration _sign(Color color) => BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: _ink, width: 1.4),
    boxShadow: const [
      BoxShadow(color: Color(0x66593B30), offset: Offset(0, 3)),
    ],
  );

  Widget _button(String label, VoidCallback? onPressed) => FilledButton(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 48),
      backgroundColor: _green,
      disabledBackgroundColor: const Color(0xFFE6D3AF),
      disabledForegroundColor: _ink,
    ),
    onPressed: onPressed,
    child: Text(label),
  );
}
