import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/pilot_effects.dart';
import '../challenges/game_session.dart';
import '../challenges/game_store.dart';
import '../challenges/scored_question.dart';
import '../content/curriculum.dart';
import '../home/noor_lantern.dart';
import '../progress/lesson_progress.dart';
import '../progress/progress_store.dart';
import '../progress/reward_store.dart';
import '../review/review_store.dart';
import '../settings/settings_controller.dart';
import 'w05_content.dart';
import 'w05_scene_art.dart';
import 'wudu_courtyard_frame.dart';

const _ink = Color(0xFF184843);
const _paper = Color(0xFFFFEBC1);
const _gold = Color(0xFFFFCD73);
const _scope = ProgressScope.preview;

class W05Mission extends ConsumerStatefulWidget {
  const W05Mission({super.key, required this.content, required this.onExit});

  final W05Content content;
  final VoidCallback onExit;

  @override
  ConsumerState<W05Mission> createState() => _W05MissionState();
}

class _W05MissionState extends ConsumerState<W05Mission> {
  final _discovered = <W05Part>{};
  final _matches = <int, String>{};
  W05Part? _focus;
  String? _selected;
  String? _notice;
  GameSession? _session;
  bool _sorting = false;
  bool _busy = false;
  bool _error = false;
  int _reaction = 0;

  W05Content get _content => widget.content;

  bool get _canMatch =>
      !_busy &&
      !_error &&
      _session?.current != null &&
      _session?.feedback == null;

  void _discover(W05Part part, String tool) {
    setState(() {
      _focus = part;
      _selected = null;
      if (tool == _content.toolFor(part)) {
        _discovered.add(part);
        _notice = null;
        _reaction++;
      } else {
        _notice = 'جرّب الأداة المضيئة.';
      }
    });
    _effect(_notice == null ? AdventureEffect.place : AdventureEffect.retry);
  }

  void _onPart(W05Part part) {
    if (_selected case final tool?) {
      _discover(part, tool);
    } else {
      setState(() {
        _focus = part;
        _notice = null;
      });
    }
  }

  void _select(String id) {
    if (!_sorting && _focus != null && !_discovered.contains(_focus)) {
      _discover(_focus!, id);
      return;
    }
    setState(() => _selected = _selected == id ? null : id);
    _effect(AdventureEffect.pickup);
  }

  void _effect(AdventureEffect effect) =>
      ref.read(pilotEffectsProvider).playAdventure(effect);

  Future<void> _open({String? replayOf}) async {
    if (_busy) return;
    setState(() {
      _sorting = true;
      _busy = true;
      _error = false;
      _selected = null;
    });
    try {
      final random = Random.secure();
      final id =
          '${DateTime.now().microsecondsSinceEpoch}-${random.nextInt(1 << 30)}';
      final session = await ref
          .read(gameStoreProvider)
          .open(
            _scope,
            W05Content.progressId,
            GameSession.start(id, _content.plan, random),
            replayOf: replayOf,
          );
      if (mounted) setState(() => _show(session));
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _show(GameSession session) {
    _session = session;
    _notice = null;
    _selected = null;
    _matches.clear();
    final answer =
        (session.finished ? session.attempts.last : session.feedback)?.answer;
    if (answer != null) _matches.addEntries(answer.asMap().entries);
  }

  Future<void> _save(GameSession? next) async {
    if (_busy || _error || next == null) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(gameStoreProvider)
          .save(_scope, WorldId.ibadah, W05Content.progressId, next);
      if (!mounted) return;
      ref.invalidate(reviewHistoryFor(_scope));
      if (next.finished) {
        ref.invalidate(progressProvider(_scope));
        ref.invalidate(previewRewardsProvider);
      }
      _effect(
        next.finished
            ? AdventureEffect.finish
            : next.feedback?.correct == false
            ? AdventureEffect.retry
            : AdventureEffect.place,
      );
      setState(() {
        _show(next);
        _reaction++;
      });
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _match(int target, String tool) {
    if (!_canMatch) return;
    final help = _session?.assistedOrder;
    if (help != null && help[target] != tool) {
      _effect(AdventureEffect.retry);
      setState(() => _notice = 'ابحث عن الأداة المضيئة.');
      return;
    }
    setState(() {
      _matches.removeWhere((key, value) => value == tool);
      _matches[target] = tool;
      _selected = null;
      _notice = null;
    });
    _effect(AdventureEffect.place);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(settingsProvider);
    final progress = ref.watch(progressProvider(_scope)).asData?.value;
    final completed =
        progress?.records[W05Content.progressId]?.completed == true;
    final session = _session;
    final attempt = session?.finished == true
        ? session!.attempts.last
        : session?.feedback;
    final focus = _focus;
    final note = !_sorting && focus != null && _discovered.contains(focus)
        ? _content.notes[focus]
        : attempt?.correct == true
        ? _content.sorting.explanation
        : null;
    final title = _sorting ? 'تحدّي الفرز' : 'رواق الفوانيس';
    final caption = _error
        ? 'تعذّر فتح الجولة أو حفظها.'
        : _notice ??
              (_sorting
                  ? attempt?.correct == true
                        ? attempt!.assisted
                              ? 'أكملتها مع نور!'
                              : 'أكملتها بنفسك!'
                        : attempt?.correct == false
                        ? 'جرّب توزيع الأدوات مرة أخرى.'
                        : session?.usesAssistance == true
                        ? 'اتبع الضوء يا صديقي.'
                        : _content.sorting.prompt
                  : focus != null && !_discovered.contains(focus)
                  ? 'اختر الأداة المضيئة.'
                  : _discovered.length == W05Part.values.length
                  ? 'وجدت القطع كلّها!'
                  : 'المس قطعة أو اسحب إليها أداة.');
    return WuduCourtyardFrame(
      title: title,
      onExit: widget.onExit,
      child: LayoutBuilder(
        builder: (context, bounds) {
          final wide = bounds.maxWidth >= 640;
          final tileWidth = min(
            wide ? 194.0 : 172.0,
            (bounds.maxWidth - (wide ? 66 : 44)) / (wide ? 4 : 2),
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              const RepaintBoundary(
                child: CustomPaint(painter: W05ArcadeArt()),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: max(0, bounds.maxHeight - 24),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _caption(caption, note, attempt),
                      const SizedBox(height: 12),
                      if (_sorting)
                        if (session != null)
                          _challenge(session, wide, bounds.maxWidth)
                        else
                          const SizedBox(height: 108)
                      else
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final part in W05Part.values)
                              _dropSpot(
                                label: part.label,
                                width: tileWidth,
                                active: part == focus,
                                canEdit: true,
                                onDrop: (tool) => _discover(part, tool),
                                onTap: () => _onPart(part),
                                child: _partArt(
                                  part,
                                  done: _discovered.contains(part),
                                ),
                                detail: _discovered.contains(part)
                                    ? _content.boundaries[part]
                                    : null,
                              ),
                          ],
                        ),
                      const SizedBox(height: 12),
                      if (!_sorting || _canMatch) _tools(session),
                      const SizedBox(height: 8),
                      if (_error)
                        _button('أعد فتح الجولة', _open)
                      else if (!_sorting)
                        if (_discovered.length == W05Part.values.length ||
                            completed)
                          _button('إلى تحدّي الفرز', _open)
                        else
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              '${MaterialLocalizations.of(context).formatDecimal(_discovered.length)} / ٤',
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                color: _paper,
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                              ),
                            ),
                          )
                      else if (session?.finished == true)
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            _button(
                              'أعد التحدّي',
                              _busy ? null : () => _open(replayOf: session!.id),
                            ),
                            _button('إلى الخريطة', widget.onExit),
                          ],
                        )
                      else if (attempt != null)
                        _button(
                          attempt.correct == true
                              ? 'إنهاء التحدّي'
                              : 'جرّب مجددًا',
                          _busy ? null : () => _save(session?.advance()),
                        ),
                      if (_canMatch)
                        _button(
                          'تحقّق',
                          _matches.length != _content.sorting.targets.length
                              ? null
                              : () => _save(
                                  session?.submit([
                                    for (
                                      var i = 0;
                                      i < _content.sorting.targets.length;
                                      i++
                                    )
                                      _matches[i]!,
                                  ]),
                                ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _caption(
    String caption,
    String? note,
    GameAttempt? attempt,
  ) => Container(
    constraints: const BoxConstraints(maxWidth: 620),
    padding: const EdgeInsetsDirectional.fromSTEB(4, 5, 12, 5),
    decoration: BoxDecoration(
      color: _paper,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFAA825D), width: 2),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        NoorReaction(
          size: 62,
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
                  'مراجعة البالغين',
                  style: TextStyle(fontWeight: FontWeight.w800, color: _ink),
                ),
                Text(
                  caption,
                  style: const TextStyle(
                    fontSize: 17,
                    color: _ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (note != null)
                  Text(note, style: const TextStyle(fontSize: 17, color: _ink)),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _challenge(GameSession session, bool wide, double width) {
    final sorting = _content.sorting;
    final help = session.assistedOrder;
    final next = List.generate(
      sorting.targets.length,
      (i) => i,
    ).where((i) => !_matches.containsKey(i)).firstOrNull;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: [
        for (final (i, target) in sorting.targets.indexed)
          _dropSpot(
            label: target.label,
            width: min(wide ? 310 : 280, wide ? (width - 40) / 2 : width - 24),
            active: next == i && help != null,
            canEdit: _canMatch,
            onDrop: (tool) => _match(i, tool),
            onTap: () {
              if (_selected case final tool?) {
                _match(i, tool);
              } else if (_matches.containsKey(i)) {
                setState(() => _matches.remove(i));
              }
            },
            detail: sorting.items
                .where((item) => item.id == _matches[i])
                .firstOrNull
                ?.label,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final part in W05Part.values.where(
                  (part) => _content.targetFor(part) == i,
                ))
                  Flexible(child: _partArt(part)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _tools(GameSession? session) {
    final sorting = _content.sorting;
    final next = List.generate(
      sorting.targets.length,
      (i) => i,
    ).where((i) => !_matches.containsKey(i)).firstOrNull;
    final focus = _focus;
    final order = session?.assistedOrder;
    final hint = _sorting
        ? (next == null || order == null ? null : order[next])
        : (focus == null || _discovered.contains(focus)
              ? null
              : _content.toolFor(focus));
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        for (final tool
            in _sorting ? session!.optionsFor(sorting) : sorting.items)
          Draggable<String>(
            data: tool.id,
            ignoringFeedbackSemantics: true,
            feedback: Material(
              type: MaterialType.transparency,
              child: _tool(tool, lit: true),
            ),
            child: Semantics(
              button: true,
              selected: _selected == tool.id,
              label: tool.label,
              value: hint == tool.id ? 'مضيئة' : null,
              onTap: () => _select(tool.id),
              child: ExcludeSemantics(
                child: InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: () => _select(tool.id),
                  child: _tool(
                    tool,
                    lit: _selected == tool.id || hint == tool.id,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _tool(AnswerOption tool, {required bool lit}) {
    final wipe = tool.id == _content.toolFor(W05Part.head);
    return Container(
      constraints: const BoxConstraints(minWidth: 88, minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: lit ? _gold : _paper,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _ink, width: lit ? 3 : 1.5),
        boxShadow: const [
          BoxShadow(color: Color(0x663B251E), offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            wipe ? Icons.pan_tool_outlined : Icons.water_drop_rounded,
            size: 23,
            color: _ink,
          ),
          const SizedBox(width: 6),
          Text(
            tool.label,
            style: const TextStyle(
              color: _ink,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropSpot({
    required String label,
    required double width,
    required bool active,
    required bool canEdit,
    required ValueChanged<String> onDrop,
    required VoidCallback onTap,
    required Widget child,
    String? detail,
  }) => DragTarget<String>(
    onWillAcceptWithDetails: (_) => canEdit,
    onAcceptWithDetails: (drop) => onDrop(drop.data),
    builder: (context, candidates, _) {
      final lit = active || candidates.isNotEmpty;
      return Semantics(
        button: canEdit,
        label: label,
        value: detail,
        onTap: canEdit ? onTap : null,
        child: ExcludeSemantics(
          child: Material(
            color: lit ? _gold : _paper,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(19),
              side: BorderSide(
                color: lit ? _ink : const Color(0xFFB0825C),
                width: lit ? 3 : 2,
              ),
            ),
            elevation: 3,
            child: InkWell(
              onTap: canEdit ? onTap : null,
              borderRadius: BorderRadius.circular(19),
              child: SizedBox(
                width: width,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(5, 4, 5, 6),
                  child: Column(
                    children: [
                      child,
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (detail != null)
                        Text(
                          detail,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _partArt(W05Part part, {bool done = false}) => SizedBox(
    width: 102,
    height: 68,
    child: CustomPaint(painter: W05PartArt(part, done: done)),
  );

  Widget _button(String text, VoidCallback? onPressed) => FilledButton(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 48),
      backgroundColor: _ink,
    ),
    onPressed: onPressed,
    child: Text(text),
  );
}
