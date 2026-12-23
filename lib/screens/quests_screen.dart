import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/time_block.dart';
import '../models/time_block_kind.dart';
import '../models/project.dart';
import '../models/todo_item.dart';
import '../models/daily_template.dart';
import '../services/chime_service.dart';
import '../services/focus_audio/focus_audio_controller.dart';
import '../services/hive_service.dart';
import '../services/haptic_service.dart';
import '../services/schedule_rollover_service.dart';
import '../services/wind_down_summary.dart';
import '../widgets/brand_logo.dart';
import '../widgets/liquid_glass/liquid_glass.dart';
import '../widgets/schedule/active_box_focus_bar.dart';
import '../widgets/schedule/hour_box_tile.dart';
import '../widgets/schedule/now_time_indicator.dart';
import '../widgets/schedule/wind_down_strip.dart';

class QuestsScreen extends StatefulWidget {
  const QuestsScreen({super.key});

  @override
  State<QuestsScreen> createState() => _QuestsScreenState();
}

class _QuestsScreenState extends State<QuestsScreen> {
  static const double _hourHeight = 100.0;

  DateTime _selectedDate = DateTime.now();
  late Timer _nowTimer;
  /// Isolated live clock — drives only the now-line + focus bar, not the
  /// whole schedule tree every second.
  final ValueNotifier<DateTime> _nowNotifier =
      ValueNotifier<DateTime>(DateTime.now());
  int _lastStructuralMinute = DateTime.now().minute;
  int _lastStructuralHour = DateTime.now().hour;
  bool _isEditMode = false;
  String? _draggingBlockId;
  String? _settlingBlockId;
  double _dragTilt = 0;
  double _dragLift = 0;
  double? _magneticSlotTop;
  double _lastDragDy = 0;
  final ScrollController _scrollController = ScrollController();
  bool _didInitialScroll = false;
  int _lastRolloverNoticeCount = 0;

  DateTime get _now => _nowNotifier.value;

  @override
  void initState() {
    super.initState();
    _nowTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      // IndexedStack keeps this tab mounted; skip work while offstage.
      if (!TickerMode.of(context)) return;

      final n = DateTime.now();
      _nowNotifier.value = n;

      // Soft rollover check every ~30s
      if (n.second == 0 || n.second == 30) {
        _runRollover();
      }

      // Hour labels / isActive / isPast only need minute-level refreshes.
      if (n.minute != _lastStructuralMinute ||
          n.hour != _lastStructuralHour) {
        _lastStructuralMinute = n.minute;
        _lastStructuralHour = n.hour;
        setState(() {});
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureDefaultTemplate();
      _runRollover();
      _jumpToNow(animated: false);
      _didInitialScroll = true;
    });
  }

  @override
  void dispose() {
    _nowTimer.cancel();
    _nowNotifier.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool get _isSelectedToday =>
      _selectedDate.year == _now.year &&
      _selectedDate.month == _now.month &&
      _selectedDate.day == _now.day;

  Future<void> _runRollover() async {
    final hive = Provider.of<HiveService>(context, listen: false);
    final created =
        await ScheduleRolloverService(hive).processOverdue(now: _now);
    if (!mounted || created.isEmpty) return;
    if (created.length != _lastRolloverNoticeCount) {
      _lastRolloverNoticeCount = created.length;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: LiquidGlassTokens.mist,
          content: Text(
            created.length == 1
                ? 'Carried over “${created.first.title}” to the next open slot'
                : 'Carried over ${created.length} unfinished boxes',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    }
  }

  Future<void> _ensureDefaultTemplate() async {
    final hive = Provider.of<HiveService>(context, listen: false);
    if (hive.templatesBox.isNotEmpty) return;
    final projectId =
        hive.projectsBox.values.isNotEmpty ? hive.projectsBox.values.first.id : null;
    await hive.saveTemplate(
      DailyTemplate(
        id: 'default_focus_day',
        name: 'Focus Day',
        slots: [
          TemplateSlot(
            title: 'Deep work',
            startMinuteOfDay: 9 * 60,
            durationMinutes: 60,
            kind: TimeBlockKind.deepWork,
            projectId: projectId,
          ),
          TemplateSlot(
            title: 'Quick win: send reach-out',
            startMinuteOfDay: 10 * 60 + 5,
            durationMinutes: 10,
            kind: TimeBlockKind.micro,
            projectId: projectId,
          ),
          TemplateSlot(
            title: 'Concept work',
            startMinuteOfDay: 10 * 60 + 30,
            durationMinutes: 60,
            kind: TimeBlockKind.concept,
            projectId: projectId,
          ),
          TemplateSlot(
            title: 'Break',
            startMinuteOfDay: 11 * 60 + 30,
            durationMinutes: 15,
            kind: TimeBlockKind.breakBlock,
            projectId: projectId,
          ),
          TemplateSlot(
            title: 'Creative time',
            startMinuteOfDay: 13 * 60,
            durationMinutes: 60,
            kind: TimeBlockKind.creative,
            projectId: projectId,
          ),
          TemplateSlot(
            title: 'Schedule meeting',
            startMinuteOfDay: 14 * 60 + 10,
            durationMinutes: 5,
            kind: TimeBlockKind.micro,
            projectId: projectId,
          ),
          TemplateSlot(
            title: 'Health / gym',
            startMinuteOfDay: 17 * 60,
            durationMinutes: 45,
            kind: TimeBlockKind.health,
            projectId: projectId,
          ),
          TemplateSlot(
            title: 'Free / buffer',
            startMinuteOfDay: 18 * 60,
            durationMinutes: 30,
            kind: TimeBlockKind.free,
            projectId: projectId,
          ),
        ],
      ),
    );
  }

  void _jumpToNow({bool animated = true}) {
    if (!_scrollController.hasClients) return;
    final offset =
        ((_now.hour * _hourHeight) + (_now.minute / 60.0 * _hourHeight) - 120)
            .clamp(0.0, _scrollController.position.maxScrollExtent);
    if (animated) {
      _scrollController.animateTo(
        offset,
        duration: LiquidGlassTokens.springDuration,
        curve: LiquidGlassTokens.springCurve,
      );
    } else {
      _scrollController.jumpTo(offset);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hiveService = Provider.of<HiveService>(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const BrandLogo(size: 28),
        actions: [
          Row(
            children: [
              Text(
                'DRAG',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.25),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(width: 4),
              Switch.adaptive(
                value: _isEditMode,
                onChanged: (v) {
                  HapticService.light();
                  setState(() => _isEditMode = v);
                },
                activeColor: LiquidGlassTokens.accent,
              ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.view_day_outlined,
                color: LiquidGlassTokens.accent),
            tooltip: 'Daily templates',
            onPressed: () {
              HapticService.medium();
              _showTemplatesSheet();
            },
          ),
          IconButton(
            icon: Icon(Icons.auto_awesome,
                color: LiquidGlassTokens.accent),
            tooltip: 'Auto-Schedule Day',
            onPressed: () {
              HapticService.medium();
              _showAutoScheduleDialog();
            },
          ),
          IconButton(
            icon: Icon(Icons.settings_suggest,
                color: LiquidGlassTokens.accent),
            tooltip: 'Magic Schedule Settings',
            onPressed: () {
              HapticService.medium();
              _showMagicScheduleSettings();
            },
          ),
        ],
      ),
      body: ValueListenableBuilder<AmbientGlassMood>(
        valueListenable: AmbientGlass.notifier,
        builder: (context, mood, _) {
          return AnimatedContainer(
            duration: LiquidGlassTokens.springDuration,
            curve: LiquidGlassTokens.springCurve,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(mood.backdropTop, LiquidGlassTokens.deepSlate, 0.35) ??
                      mood.backdropTop,
                  mood.backdropMid,
                ],
              ),
            ),
            child: Column(
              children: [
                _buildDayPicker(),
                ValueListenableBuilder(
                  valueListenable: hiveService.timeBlocksBox.listenable(),
                  builder: (context, Box<TimeBlock> box, _) {
                    final blocks = box.values
                        .where((b) =>
                            b.startTime.year == _selectedDate.year &&
                            b.startTime.month == _selectedDate.month &&
                            b.startTime.day == _selectedDate.day &&
                            !b.isDismissed)
                        .toList();
                    final summary = WindDownSummary.fromBlocks(blocks);

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ValueListenableBuilder<DateTime>(
                          valueListenable: _nowNotifier,
                          builder: (context, now, _) {
                            TimeBlock? active;
                            final isToday = _selectedDate.year == now.year &&
                                _selectedDate.month == now.month &&
                                _selectedDate.day == now.day;
                            if (isToday) {
                              for (final b in blocks) {
                                if (b.contains(now) && !b.isCompleted) {
                                  active = b;
                                  break;
                                }
                              }
                            }
                            final current = active;
                            final project = current != null
                                ? hiveService.projectsBox.get(current.projectId)
                                : null;

                            return ActiveBoxFocusBar(
                              activeBlock: current,
                              now: now,
                              projectColor: project != null
                                  ? Color(project.colorValue)
                                  : null,
                              projectEmoji: project?.emoji,
                              audioController: focusAudioController,
                              showAudioWhenIdle: true,
                              onJumpToNow: () {
                                HapticService.selection();
                                if (!_isSelectedToday) {
                                  setState(() => _selectedDate = DateTime(
                                        now.year,
                                        now.month,
                                        now.day,
                                      ));
                                }
                                WidgetsBinding.instance
                                    .addPostFrameCallback((_) => _jumpToNow());
                              },
                              onComplete: current == null
                                  ? null
                                  : () => _completeBlock(current),
                              onOpen: current == null
                                  ? null
                                  : () => _showEditBlockDialog(current),
                            );
                          },
                        ),
                        WindDownStrip(
                          summary: summary,
                          isToday: _isSelectedToday,
                          onOpen: () => _openWindDown(summary),
                        ),
                      ],
                    );
                  },
                ),
                Expanded(
                  child: ValueListenableBuilder(
                    valueListenable: hiveService.timeBlocksBox.listenable(),
                    builder: (context, Box<TimeBlock> box, _) {
                      final blocks = box.values
                          .where((b) =>
                              b.startTime.year == _selectedDate.year &&
                              b.startTime.month == _selectedDate.month &&
                              b.startTime.day == _selectedDate.day &&
                              !b.isDismissed)
                          .toList();

                      if (_didInitialScroll &&
                          _isSelectedToday &&
                          !_scrollController.hasClients) {
                        WidgetsBinding.instance.addPostFrameCallback(
                            (_) => _jumpToNow(animated: false));
                      }

                      return _buildTimelineGrid(blocks);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          HapticService.light();
          _showAddTimeBoxDialog();
        },
        backgroundColor: LiquidGlassTokens.accent,
        foregroundColor: Colors.black87,
        icon: const Icon(Icons.more_time),
        label: const Text('Box', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }

  Widget _buildDayPicker() {
    return SizedBox(
      height: 96,
      child: ListView.builder(
        physics: const BouncingScrollPhysics(),
        scrollDirection: Axis.horizontal,
        itemCount: 14,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        itemBuilder: (context, index) {
          final date = DateTime.now()
              .subtract(Duration(days: DateTime.now().weekday - 1))
              .add(Duration(days: index));
          final isSelected = date.year == _selectedDate.year &&
              date.month == _selectedDate.month &&
              date.day == _selectedDate.day;
          final isToday = date.year == _now.year &&
              date.month == _now.month &&
              date.day == _now.day;

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: LiquidGlassSurface(
              borderRadius: BorderRadius.circular(16),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              tint: isSelected ? LiquidGlassTokens.accent : Colors.white,
              blurSigma: 12,
              enableBlur: false,
              border: Border.all(
                color: isSelected
                    ? LiquidGlassTokens.accent.withValues(alpha: 0.7)
                    : isToday
                        ? LiquidGlassTokens.accent.withValues(alpha: 0.4)
                        : LiquidGlassTokens.glassBorderSoft,
              ),
              onTap: () {
                HapticService.selection();
                setState(() => _selectedDate = date);
              },
              child: SizedBox(
                width: 36,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN']
                          [date.weekday - 1],
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white54,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${date.day}',
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimelineGrid(List<TimeBlock> blocks) {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
      child: Stack(
        children: [
          Column(
            children: List.generate(24, (index) {
              final isCurrentHour = _isSelectedToday && _now.hour == index;
              return SizedBox(
                height: _hourHeight,
                child: Row(
                  children: [
                    SizedBox(
                      width: 50,
                      child: Text(
                        '${index == 0 ? 12 : index > 12 ? index - 12 : index} ${index >= 12 ? 'PM' : 'AM'}',
                        style: TextStyle(
                          color: isCurrentHour
                              ? LiquidGlassTokens.accent
                              : Colors.white24,
                          fontSize: 10,
                          fontWeight:
                              isCurrentHour ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: Colors.white.withValues(
                          alpha: isCurrentHour ? 0.14 : 0.05,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          if (_magneticSlotTop != null)
            Positioned(
              top: _magneticSlotTop,
              left: 56,
              right: 0,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _draggingBlockId != null ? 1 : 0,
                  duration: const Duration(milliseconds: 120),
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      gradient: LinearGradient(
                        colors: [
                          LiquidGlassTokens.accent.withValues(alpha: 0.0),
                          LiquidGlassTokens.accent.withValues(alpha: 0.85),
                          LiquidGlassTokens.accent.withValues(alpha: 0.0),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              LiquidGlassTokens.accent.withValues(alpha: 0.35),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (_isSelectedToday)
            ValueListenableBuilder<DateTime>(
              valueListenable: _nowNotifier,
              builder: (context, now, _) {
                // Positioned must be a direct Stack child.
                return Positioned(
                  top: NowTimeIndicator.topFor(now, _hourHeight),
                  left: 50,
                  right: 0,
                  child: NowTimeIndicator(
                    now: now,
                    hourHeight: _hourHeight,
                  ),
                );
              },
            ),
          ...blocks.map((block) => _positionedBlock(block)),
        ],
      ),
    );
  }

  void _completeBlock(TimeBlock block, {bool? forceCompleted}) {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    final next = forceCompleted ?? !block.isCompleted;
    HapticService.success();
    hiveService.updateTimeBlock(block.copyWith(isCompleted: next));
    if (next) {
      final soundsOn = hiveService.settings.checkOffSounds;
      ChimeService.playCheckOff(enabled: soundsOn);
    }
  }

  Future<void> _openWindDown(WindDownSummary summary) async {
    final hive = Provider.of<HiveService>(context, listen: false);
    await showWindDownSheet(
      context: context,
      summary: summary,
      onCloseOut: (note) async {
        if (note.isEmpty) return;
        // Attach reflection to the last completed box of the day, or create a
        // lightweight end-of-day note box so nothing is lost.
        final dayBlocks = hive.timeBlocksBox.values
            .where((b) =>
                b.startTime.year == _selectedDate.year &&
                b.startTime.month == _selectedDate.month &&
                b.startTime.day == _selectedDate.day &&
                !b.isDismissed)
            .toList()
          ..sort((a, b) => b.endTime.compareTo(a.endTime));
        TimeBlock? anchor;
        for (final b in dayBlocks) {
          if (b.isCompleted) {
            anchor = b;
            break;
          }
        }
        anchor ??= dayBlocks.isEmpty ? null : dayBlocks.first;
        if (anchor != null) {
          final existing = anchor.reflectionNote?.trim();
          final merged = (existing == null || existing.isEmpty)
              ? note
              : '$existing\n$note';
          await hive.updateTimeBlock(anchor.copyWith(reflectionNote: merged));
        } else {
          final projectId = hive.projectsBox.values.isNotEmpty
              ? hive.projectsBox.values.first.id
              : 'general';
          final start = DateTime(
            _selectedDate.year,
            _selectedDate.month,
            _selectedDate.day,
            21,
            0,
          );
          await hive.updateTimeBlock(
            TimeBlock(
              id: const Uuid().v4(),
              title: 'Wind-down note',
              projectId: projectId,
              startTime: start,
              endTime: start.add(const Duration(minutes: 5)),
              kind: TimeBlockKind.free,
              isCompleted: true,
              reflectionNote: note,
            ),
          );
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: LiquidGlassTokens.mist,
              content: Text(
                'Day closed gently — see you tomorrow',
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        }
      },
    );
  }

  Widget _positionedBlock(TimeBlock block) {
    final startOffset = (block.startTime.hour * _hourHeight) +
        (block.startTime.minute / 60.0 * _hourHeight);
    final durationHours =
        block.endTime.difference(block.startTime).inMinutes / 60.0;
    final height = (durationHours * _hourHeight).clamp(28.0, 2400.0);

    final hiveService = Provider.of<HiveService>(context, listen: false);
    final project = hiveService.projectsBox.get(block.projectId);
    final color = Color(project?.colorValue ?? 0xFF5EEAD4);
    final isActive = _isSelectedToday && block.contains(_now);
    final isPast = block.endTime.isBefore(_now);
    final dragging = _draggingBlockId == block.id;
    final settling = _settlingBlockId == block.id;

    return Positioned(
      top: startOffset,
      left: 60,
      right: 0,
      child: HourBoxTile(
        block: block,
        height: height,
        color: color,
        emoji: project?.emoji,
        isEditMode: _isEditMode,
        isDragging: dragging,
        isSettling: settling,
        dragTilt: dragging ? _dragTilt : 0,
        dragLift: dragging ? _dragLift : (settling ? 4 : 0),
        isActive: isActive,
        isPast: isPast,
        onTap: () => _showEditBlockDialog(block),
        onToggleComplete: () => _completeBlock(block),
        onDismissRollover: block.isCarriedOver
            ? () {
                HapticService.light();
                hiveService.updateTimeBlock(
                  block.copyWith(isDismissed: true),
                );
              }
            : null,
        onVerticalDragStart: (_) {
          HapticService.selection();
          setState(() {
            _draggingBlockId = block.id;
            _settlingBlockId = null;
            _dragTilt = 0.035;
            _dragLift = 10;
            _lastDragDy = 0;
            _magneticSlotTop = startOffset;
          });
        },
        onVerticalDragUpdate: (details) {
          if (_draggingBlockId != block.id) return;
          final newOffset = startOffset + details.delta.dy;
          var newHour = (newOffset / _hourHeight).floor();
          final newMinute =
              ((newOffset % _hourHeight) / _hourHeight * 60).round();
          var snappedMinute = (newMinute / 5).round() * 5;
          if (snappedMinute >= 60) {
            newHour += 1;
            snappedMinute = 0;
          }
          // Stay at end-of-day rather than wrapping hour then clamping to 23:00.
          if (newHour > 23) {
            newHour = 23;
            snappedMinute = 55;
          } else if (newHour < 0) {
            newHour = 0;
            snappedMinute = 0;
          }
          final newStartTime = DateTime(
            block.startTime.year,
            block.startTime.month,
            block.startTime.day,
            newHour,
            snappedMinute,
          );
          final magneticTop =
              (newHour * _hourHeight) + (snappedMinute / 60.0 * _hourHeight);
          final tilt =
              (details.delta.dy * 0.012).clamp(-0.08, 0.08) + _lastDragDy * 0.002;
          _lastDragDy = details.delta.dy;
          setState(() {
            _dragTilt = tilt.toDouble();
            _dragLift = 12;
            _magneticSlotTop = magneticTop;
          });
          if (newStartTime != block.startTime) {
            final duration = block.endTime.difference(block.startTime);
            hiveService.updateTimeBlock(
              block.copyWith(
                startTime: newStartTime,
                endTime: newStartTime.add(duration),
              ),
            );
          }
        },
        onVerticalDragEnd: (_) {
          HapticService.light();
          setState(() {
            _draggingBlockId = null;
            _settlingBlockId = block.id;
            _dragTilt = 0;
            _dragLift = 0;
            _magneticSlotTop = null;
          });
          Future<void>.delayed(const Duration(milliseconds: 320), () {
            if (!mounted) return;
            if (_settlingBlockId == block.id) {
              setState(() => _settlingBlockId = null);
            }
          });
        },
      ),
    );
  }

  void _showTemplatesSheet() {
    final hive = Provider.of<HiveService>(context, listen: false);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: LiquidGlassCard(
            animateIn: true,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: ValueListenableBuilder(
              valueListenable: hive.templatesBox.listenable(),
              builder: (context, Box<DailyTemplate> box, _) {
                final templates = box.values.toList()
                  ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
                final maxHeight =
                    MediaQuery.of(context).size.height * 0.72;
                return ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxHeight),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      const Text(
                        'Daily Templates',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'One-tap apply a calm ADHD-friendly day structure.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.55),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: templates.length,
                          itemBuilder: (context, index) {
                            final t = templates[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: LiquidGlassSurface(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                onTap: () async {
                                  Navigator.pop(context);
                                  await hive.applyTemplateToDay(
                                      t, _selectedDate);
                                  HapticService.success();
                                  if (mounted) {
                                    ScaffoldMessenger.of(this.context)
                                        .showSnackBar(
                                      SnackBar(
                                        content: Text('Applied “${t.name}”'),
                                        backgroundColor:
                                            LiquidGlassTokens.mist,
                                      ),
                                    );
                                  }
                                },
                                child: Row(
                                  children: [
                                    Icon(Icons.view_day_outlined,
                                        color: LiquidGlassTokens.accent,
                                        size: 20),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            t.name,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            '${t.slots.length} boxes',
                                            style: TextStyle(
                                              color: Colors.white
                                                  .withValues(alpha: 0.45),
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Edit',
                                      icon: const Icon(Icons.edit_outlined,
                                          color: Colors.white54, size: 18),
                                      onPressed: () {
                                        Navigator.pop(context);
                                        _showTemplateEditor(t);
                                      },
                                    ),
                                    const Icon(Icons.chevron_right,
                                        color: Colors.white38),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: LiquidGlassButton(
                              label: 'Save today as template',
                              style: LiquidGlassButtonStyle.glass,
                              icon: Icons.save_alt_rounded,
                              expand: true,
                              onPressed: () async {
                                Navigator.pop(context);
                                final name = await _promptText(
                                    'Template name', 'My Day');
                                if (name == null || name.trim().isEmpty) {
                                  return;
                                }
                                await hive.saveDayAsTemplate(
                                  name: name.trim(),
                                  day: _selectedDate,
                                );
                                HapticService.success();
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LiquidGlassButton(
                        label: 'New blank template',
                        style: LiquidGlassButtonStyle.ghost,
                        icon: Icons.add,
                        onPressed: () {
                          Navigator.pop(context);
                          _showTemplateEditor(
                            DailyTemplate(
                              id: const Uuid().v4(),
                              name: 'New Template',
                              slots: const [],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<String?> _promptText(String title, String initial) async {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: LiquidGlassTokens.mist,
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          autofocus: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.06),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('SAVE'),
          ),
        ],
      ),
    );
  }

  void _showTemplateEditor(DailyTemplate template) {
    final hive = Provider.of<HiveService>(context, listen: false);
    final nameController = TextEditingController(text: template.name);
    final slots = List<TemplateSlot>.from(template.slots);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: LiquidGlassCard(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.72,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Template Editor',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        style: const TextStyle(color: Colors.white),
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: 'Name',
                          labelStyle: const TextStyle(color: Colors.white54),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.05),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          itemCount: slots.length,
                          itemBuilder: (context, i) {
                            final s = slots[i];
                            final startH = s.startMinuteOfDay ~/ 60;
                            final startM = s.startMinuteOfDay % 60;
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(s.title,
                                  style: const TextStyle(color: Colors.white)),
                              subtitle: Text(
                                '${s.kind.label} · ${startH.toString().padLeft(2, '0')}:${startM.toString().padLeft(2, '0')} · ${s.durationMinutes}m',
                                style: const TextStyle(color: Colors.white54),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.redAccent),
                                onPressed: () =>
                                    setModalState(() => slots.removeAt(i)),
                              ),
                            );
                          },
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: TimeBlockKind.values.map((k) {
                          return LiquidGlassChip(
                            label: '+ ${k.label}',
                            color: k.accent,
                            icon: k.icon,
                            onTap: () {
                              setModalState(() {
                                final lastEnd = slots.isEmpty
                                    ? 9 * 60
                                    : slots.last.startMinuteOfDay +
                                        slots.last.durationMinutes;
                                slots.add(
                                  TemplateSlot(
                                    title: k.label,
                                    startMinuteOfDay: lastEnd.clamp(0, 22 * 60),
                                    durationMinutes: k.defaultMinutes,
                                    kind: k,
                                  ),
                                );
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          if (template.id != 'default_focus_day')
                            IconButton(
                              icon: const Icon(Icons.delete_forever_outlined,
                                  color: Colors.redAccent),
                              onPressed: () async {
                                await hive.deleteTemplate(template.id);
                                if (context.mounted) Navigator.pop(context);
                              },
                            ),
                          const Spacer(),
                          LiquidGlassButton(
                            label: 'Save template',
                            onPressed: () async {
                              final name = nameController.text.trim();
                              await hive.saveTemplate(
                                template.copyWith(
                                  name: name.isEmpty ? template.name : name,
                                  slots: slots,
                                  updatedAt: DateTime.now(),
                                ),
                              );
                              HapticService.success();
                              if (context.mounted) Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAutoScheduleDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: LiquidGlassTokens.mist,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LiquidGlassTokens.radiusLg),
          side: BorderSide(color: LiquidGlassTokens.glassBorderSoft),
        ),
        title: Row(
          children: [
            Icon(Icons.auto_awesome, color: LiquidGlassTokens.accent),
            const SizedBox(width: 12),
            const Text('Magic Schedule', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          'I will look at all your open bubbles and create a focused, ADHD-friendly schedule for this day.\n\nThis will replace any existing boxes for the selected day.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LiquidGlassTokens.accent,
              foregroundColor: Colors.black,
            ),
            onPressed: () {
              Navigator.pop(context);
              _generateADHDFriendlySchedule();
            },
            child: const Text('GENERATE',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _generateADHDFriendlySchedule() async {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    final settings = hiveService.settings;
    final projects = hiveService.projectsBox.values.toList();

    List<Map<String, dynamic>> allTasks = [];
    for (var project in projects) {
      for (var todo in project.todos) {
        if (!todo.isCompleted) {
          allTasks.add({'project': project, 'todo': todo});
        }
      }
    }

    if (allTasks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No incomplete tasks found to schedule!')),
      );
      return;
    }

    allTasks.sort((a, b) {
      final aTodo = a['todo'] as TodoItem;
      final bTodo = b['todo'] as TodoItem;

      int getSortOrder(TimeOfDayCategory category) {
        switch (category) {
          case TimeOfDayCategory.morning:
            return 0;
          case TimeOfDayCategory.midDay:
            return 1;
          case TimeOfDayCategory.anytime:
            return 2;
          case TimeOfDayCategory.preBed:
            return 3;
        }
      }

      final aOrder = getSortOrder(aTodo.timeOfDay);
      final bOrder = getSortOrder(bTodo.timeOfDay);
      if (aOrder != bOrder) return aOrder.compareTo(bOrder);

      if (aTodo.dueDate != null && bTodo.dueDate == null) return -1;
      if (aTodo.dueDate == null && bTodo.dueDate != null) return 1;
      if (aTodo.dueDate != null && bTodo.dueDate != null) {
        final dateCompare = aTodo.dueDate!.compareTo(bTodo.dueDate!);
        if (dateCompare != 0) return dateCompare;
      }
      return bTodo.priority.index.compareTo(aTodo.priority.index);
    });

    final blocksToRemove = hiveService.timeBlocksBox.values
        .where((b) =>
            b.startTime.year == _selectedDate.year &&
            b.startTime.month == _selectedDate.month &&
            b.startTime.day == _selectedDate.day)
        .map((b) => b.id)
        .toList();

    for (var id in blocksToRemove) {
      await hiveService.deleteTimeBlock(id);
    }

    DateTime startTime;
    if (_isSelectedToday) {
      startTime = DateTime(_now.year, _now.month, _now.day, _now.hour + 1);
    } else {
      startTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        settings.magicScheduleStartTime,
      );
    }

    final taskDuration =
        Duration(minutes: settings.magicScheduleTaskDuration);
    final breakDuration =
        Duration(minutes: settings.magicScheduleBreakDuration);
    final tasksToSchedule =
        allTasks.take(settings.magicScheduleTaskCount).toList();

    for (int i = 0; i < tasksToSchedule.length; i++) {
      final taskData = tasksToSchedule[i];
      final project = taskData['project'] as Project;
      final todo = taskData['todo'] as TodoItem;
      final endTime = startTime.add(taskDuration);

      final kind = taskDuration.inMinutes <= 15
          ? TimeBlockKind.micro
          : TimeBlockKind.deepWork;

      final block = TimeBlock(
        id: const Uuid().v4(),
        title: todo.title,
        projectId: project.id,
        todoId: todo.id,
        startTime: startTime,
        endTime: endTime,
        kind: kind,
      );

      await hiveService.updateTimeBlock(block);

      if (breakDuration.inMinutes > 0) {
        final breakEnd = endTime.add(breakDuration);
        await hiveService.updateTimeBlock(
          TimeBlock(
            id: const Uuid().v4(),
            title: 'Break',
            projectId: project.id,
            startTime: endTime,
            endTime: breakEnd,
            kind: TimeBlockKind.breakBlock,
          ),
        );
        startTime = breakEnd;
      } else {
        startTime = endTime;
      }
    }

    HapticService.success();
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Generated ${tasksToSchedule.length} focused sessions!'),
          backgroundColor: LiquidGlassTokens.mist,
        ),
      );
    }
  }

  void _showMagicScheduleSettings() {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    final settings = hiveService.settings;

    int taskCount = settings.magicScheduleTaskCount;
    int taskDuration = settings.magicScheduleTaskDuration;
    int breakDuration = settings.magicScheduleBreakDuration;
    int startTimeHour = settings.magicScheduleStartTime;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 8,
          ),
          child: LiquidGlassCard(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome, color: LiquidGlassTokens.accent),
                    const SizedBox(width: 12),
                    const Text(
                      'Magic Schedule Settings',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Personalize how your schedule is built.',
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                ),
                const SizedBox(height: 28),
                _buildSettingSlider(
                  'Tasks per day',
                  '$taskCount tasks',
                  taskCount.toDouble(),
                  1,
                  12,
                  11,
                  (val) => setModalState(() => taskCount = val.toInt()),
                ),
                _buildSettingSlider(
                  'Focus duration',
                  '$taskDuration mins',
                  taskDuration.toDouble(),
                  5,
                  90,
                  17,
                  (val) => setModalState(() => taskDuration = val.toInt()),
                ),
                _buildSettingSlider(
                  'Break duration',
                  '$breakDuration mins',
                  breakDuration.toDouble(),
                  0,
                  60,
                  12,
                  (val) => setModalState(() => breakDuration = val.toInt()),
                ),
                _buildSettingSlider(
                  'Preferred start time',
                  '${startTimeHour == 0 ? 12 : startTimeHour > 12 ? startTimeHour - 12 : startTimeHour} ${startTimeHour >= 12 ? 'PM' : 'AM'}',
                  startTimeHour.toDouble(),
                  0,
                  23,
                  23,
                  (val) => setModalState(() => startTimeHour = val.toInt()),
                ),
                const SizedBox(height: 20),
                LiquidGlassButton(
                  label: 'Save settings',
                  expand: true,
                  onPressed: () async {
                    await hiveService.updateSettings(
                      settings.copyWith(
                        magicScheduleTaskCount: taskCount,
                        magicScheduleTaskDuration: taskDuration,
                        magicScheduleBreakDuration: breakDuration,
                        magicScheduleStartTime: startTimeHour,
                      ),
                    );
                    if (context.mounted) Navigator.pop(context);
                    HapticService.success();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingSlider(
    String title,
    String value,
    double current,
    double min,
    double max,
    int divisions,
    Function(double) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            Text(
              value,
              style: TextStyle(
                color: LiquidGlassTokens.accent,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
        Slider(
          value: current,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: LiquidGlassTokens.accent,
          inactiveColor: Colors.white10,
          onChanged: onChanged,
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  void _showAddTimeBoxDialog() => _showBlockDialog(null);

  void _showEditBlockDialog(TimeBlock block) => _showBlockDialog(block);

  void _showBlockDialog(TimeBlock? existingBlock) {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    final projects = hiveService.projectsBox.values.toList();

    final titleController =
        TextEditingController(text: existingBlock?.title ?? '');
    final reflectionController =
        TextEditingController(text: existingBlock?.reflectionNote ?? '');
    String? selectedProjectId =
        existingBlock?.projectId ?? (projects.isNotEmpty ? projects.first.id : null);
    String? selectedTodoId = existingBlock?.todoId;
    TimeBlockKind kind = existingBlock?.kind ?? TimeBlockKind.deepWork;
    int durationPreset = existingBlock?.durationMinutes ?? kind.defaultMinutes;

    TimeOfDay startTime = existingBlock != null
        ? TimeOfDay.fromDateTime(existingBlock.startTime)
        : TimeOfDay(hour: DateTime.now().hour, minute: 0);
    TimeOfDay endTime = existingBlock != null
        ? TimeOfDay.fromDateTime(existingBlock.endTime)
        : TimeOfDay(
            hour: (DateTime.now().hour + (kind.defaultMinutes ~/ 60))
                .clamp(0, 23),
            minute: kind.defaultMinutes % 60,
          );

    void applyDuration(int minutes, void Function(void Function()) setModal) {
      durationPreset = minutes;
      final startMinutes = startTime.hour * 60 + startTime.minute;
      final endMinutes = (startMinutes + minutes).clamp(0, 24 * 60 - 1);
      setModal(() {
        endTime = TimeOfDay(hour: endMinutes ~/ 60, minute: endMinutes % 60);
      });
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          if (projects.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(32),
              child: LiquidGlassCard(
                child: Center(
                  child: Text(
                    'Please create a project first!',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            );
          }
          final selectedProject = projects.firstWhere(
            (p) => p.id == selectedProjectId,
            orElse: () => projects.first,
          );
          final availableTodos = selectedProject.todos;

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: LiquidGlassCard(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      existingBlock == null ? 'New Time Box' : 'Edit Time Box',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      style: const TextStyle(color: Colors.white),
                      controller: titleController,
                      decoration: InputDecoration(
                        hintText: 'What are you boxing?',
                        hintStyle: const TextStyle(color: Colors.white24),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Box kind',
                        style: TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: TimeBlockKind.values.map((k) {
                        return LiquidGlassChip(
                          label: k.label,
                          color: k.accent,
                          icon: k.icon,
                          selected: kind == k,
                          onTap: () {
                            setModalState(() {
                              kind = k;
                              applyDuration(k.defaultMinutes, setModalState);
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text('Duration',
                        style: TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final m in [5, 10, 15, 30, 45, 60, 90])
                          LiquidGlassChip(
                            label: '${m}m',
                            color: LiquidGlassTokens.accent,
                            selected: durationPreset == m,
                            onTap: () =>
                                applyDuration(m, setModalState),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('Step 1: Select Project',
                        style: TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 50,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: projects.length,
                        itemBuilder: (context, index) {
                          final p = projects[index];
                          final isSelected = selectedProjectId == p.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: LiquidGlassChip(
                              label: '${p.emoji} ${p.name}',
                              color: Color(p.colorValue),
                              selected: isSelected,
                              onTap: () {
                                setModalState(() {
                                  selectedProjectId = p.id;
                                  selectedTodoId = null;
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),
                    if (availableTodos.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const Text('Step 2: Pick a Task (Optional)',
                          style:
                              TextStyle(color: Colors.white54, fontSize: 12)),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 40,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: availableTodos.length,
                          itemBuilder: (context, index) {
                            final todo = availableTodos[index];
                            final isSelected = selectedTodoId == todo.id;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: LiquidGlassChip(
                                label: todo.title,
                                color: Color(selectedProject.colorValue),
                                selected: isSelected,
                                onTap: () {
                                  setModalState(() {
                                    selectedTodoId =
                                        isSelected ? null : todo.id;
                                    if (selectedTodoId != null) {
                                      titleController.text = todo.title;
                                    }
                                  });
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTimePickerField('Start', startTime,
                              () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: startTime,
                            );
                            if (picked != null) {
                              setModalState(() => startTime = picked);
                              applyDuration(durationPreset, setModalState);
                            }
                          }),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTimePickerField('End', endTime,
                              () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: endTime,
                            );
                            if (picked != null) {
                              setModalState(() {
                                endTime = picked;
                                final startM =
                                    startTime.hour * 60 + startTime.minute;
                                final endM =
                                    endTime.hour * 60 + endTime.minute;
                                durationPreset =
                                    (endM - startM).clamp(5, 12 * 60);
                              });
                            }
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('5-minute reflection',
                        style: TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(height: 8),
                    TextField(
                      style: const TextStyle(color: Colors.white),
                      maxLines: 2,
                      controller: reflectionController,
                      decoration: InputDecoration(
                        hintText: 'What worked? What felt sticky?',
                        hintStyle: const TextStyle(color: Colors.white24),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        if (existingBlock != null) ...[
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.redAccent),
                            onPressed: () {
                              hiveService.deleteTimeBlock(existingBlock.id);
                              Navigator.pop(context);
                            },
                          ),
                          if (!existingBlock.isCompleted)
                            IconButton(
                              tooltip: 'Mark done',
                              icon: Icon(
                                Icons.check_circle_outline,
                                color: LiquidGlassTokens.accent,
                              ),
                              onPressed: () {
                                hiveService.updateTimeBlock(
                                  existingBlock.copyWith(isCompleted: true),
                                );
                                HapticService.success();
                                Navigator.pop(context);
                              },
                            ),
                          if (existingBlock.isCarriedOver)
                            TextButton(
                              onPressed: () {
                                hiveService.updateTimeBlock(
                                  existingBlock.copyWith(isDismissed: true),
                                );
                                Navigator.pop(context);
                              },
                              child: const Text('Dismiss',
                                  style: TextStyle(color: Colors.white54)),
                            ),
                        ],
                        const Spacer(),
                        LiquidGlassButton(
                          label: existingBlock == null
                              ? 'Create box'
                              : 'Save changes',
                          onPressed: () {
                            final title = titleController.text.trim();
                            final reflection =
                                reflectionController.text.trim();
                            if (title.isEmpty || selectedProjectId == null) {
                              return;
                            }
                            final startDT = DateTime(
                              _selectedDate.year,
                              _selectedDate.month,
                              _selectedDate.day,
                              startTime.hour,
                              startTime.minute,
                            );
                            var endDT = DateTime(
                              _selectedDate.year,
                              _selectedDate.month,
                              _selectedDate.day,
                              endTime.hour,
                              endTime.minute,
                            );
                            if (!endDT.isAfter(startDT)) {
                              endDT = startDT.add(
                                Duration(minutes: kind.defaultMinutes),
                              );
                            }

                            final block = TimeBlock(
                              id: existingBlock?.id ?? const Uuid().v4(),
                              title: title,
                              projectId: selectedProjectId!,
                              todoId: selectedTodoId,
                              startTime: startDT,
                              endTime: endDT,
                              kind: kind,
                              reflectionNote:
                                  reflection.isEmpty ? null : reflection,
                              isCompleted: existingBlock?.isCompleted ?? false,
                              rolledFromId: existingBlock?.rolledFromId,
                              isDismissed: existingBlock?.isDismissed ?? false,
                              hasRolledOver:
                                  existingBlock?.hasRolledOver ?? false,
                            );

                            hiveService.updateTimeBlock(block);
                            HapticService.success();
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimePickerField(
    String label,
    TimeOfDay time,
    VoidCallback onTap,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 8),
        LiquidGlassSurface(
          onTap: onTap,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          borderRadius: BorderRadius.circular(12),
          child: Text(
            _formatTimeOfDay(time),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  String _formatTimeOfDay(TimeOfDay tod) {
    final hour = tod.hour == 0 ? 12 : (tod.hour > 12 ? tod.hour - 12 : tod.hour);
    final ampm = tod.hour >= 12 ? 'PM' : 'AM';
    return '$hour:${tod.minute.toString().padLeft(2, '0')} $ampm';
  }
}
