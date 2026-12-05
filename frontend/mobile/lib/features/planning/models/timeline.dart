/// Blocks laid out on a day's hours: side by side where they overlap.
library;

import 'dart:math';

import 'package:ajil/features/planning/models/scheduled_block.dart';

/// A block's place on a day's column: in [lanes] columns of its own, in column [lane]; from
/// [start], minutes past midnight, for [minutes], cut at midnight.
class TimelineSlot {
  const TimelineSlot(this.block, {required this.start, required this.minutes, required this.lane, required this.lanes});

  final ScheduledBlock block;
  final int start;
  final int minutes;
  final int lane;
  final int lanes;
}

typedef _Placed = ({ScheduledBlock block, int start, int minutes});

/// [blocks] of one day laid out on its hours, by start. Overlapping ones share the width, each in
/// the first column free; a block is drawn at least [minimumMinutes] long, and that is the length
/// its overlaps are judged by.
List<TimelineSlot> timelineOf(List<ScheduledBlock> blocks, {int minimumMinutes = defaultActivityMinutes}) {
  final placed = <_Placed>[
    for (final block in blocks)
      (
        block: block,
        start: minuteOfDay(block.start),
        minutes: lengthOfBlock(block).clamp(1, minutesPerDay - minuteOfDay(block.start)),
      ),
  ]..sort((a, b) => a.start.compareTo(b.start));
  int drawnEnd(_Placed slot) => slot.start + max(slot.minutes, minimumMinutes);

  final slots = <TimelineSlot>[];
  var cluster = <(_Placed, int)>[];
  var laneEnds = <int>[];
  var clusterEnd = 0;

  void closeCluster() {
    slots.addAll([
      for (final (slot, lane) in cluster)
        TimelineSlot(slot.block, start: slot.start, minutes: slot.minutes, lane: lane, lanes: laneEnds.length),
    ]);
    cluster = [];
    laneEnds = [];
  }

  for (final slot in placed) {
    if (cluster.isNotEmpty && slot.start >= clusterEnd) closeCluster();

    var lane = laneEnds.indexWhere((end) => end <= slot.start);
    if (lane == -1) {
      lane = laneEnds.length;
      laneEnds.add(0);
    }
    laneEnds[lane] = drawnEnd(slot);
    cluster.add((slot, lane));
    clusterEnd = cluster.length == 1 ? drawnEnd(slot) : max(clusterEnd, drawnEnd(slot));
  }
  if (cluster.isNotEmpty) closeCluster();
  return slots;
}
