import 'chapel_event.dart';
import 'timer_state.dart';
import '../../core/utils/time_formatter.dart';

/// Represents a complete service programme containing an ordered sequence of activities.
class ChapelProgramme {
  final String id;
  final String name;
  final String generalNotes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isTemplate;
  final List<ChapelEvent> events;

  ChapelProgramme({
    required this.id,
    required this.name,
    this.generalNotes = '',
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isTemplate = false,
    List<ChapelEvent>? events,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        events = List.unmodifiable(
          [...(events ?? [])]..sort((a, b) => a.order.compareTo(b.order)),
        );

  /// Sum of all event durations in seconds
  int get totalDurationSeconds =>
      events.fold<int>(0, (sum, event) => sum + event.durationSeconds);

  /// Formatted total duration (e.g. "1 hr 30 mins")
  String get formattedTotalDuration =>
      TimeFormatter.formatHumanReadable(totalDurationSeconds);

  /// Total number of completed events
  int get completedEventsCount =>
      events.where((e) => e.status == EventStatus.completed).length;

  /// Total number of upcoming/remaining events
  int get upcomingEventsCount =>
      events.where((e) => e.status == EventStatus.upcoming).length;

  /// Active event, if any
  ChapelEvent? get activeEvent {
    try {
      return events.firstWhere((e) => e.status == EventStatus.active);
    } catch (_) {
      return null;
    }
  }

  ChapelProgramme copyWith({
    String? id,
    String? name,
    String? generalNotes,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isTemplate,
    List<ChapelEvent>? events,
  }) {
    return ChapelProgramme(
      id: id ?? this.id,
      name: name ?? this.name,
      generalNotes: generalNotes ?? this.generalNotes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isTemplate: isTemplate ?? this.isTemplate,
      events: events ?? this.events,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'generalNotes': generalNotes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isTemplate': isTemplate,
      'events': events.map((e) => e.toJson()).toList(),
    };
  }

  factory ChapelProgramme.fromJson(Map<String, dynamic> json) {
    final rawEvents = json['events'] as List<dynamic>? ?? [];
    return ChapelProgramme(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Untitled Programme',
      generalNotes: json['generalNotes'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      isTemplate: json['isTemplate'] as bool? ?? false,
      events: rawEvents
          .map((e) => ChapelEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Factory creating the default standard Sunday Chapel Service programme
  factory ChapelProgramme.createDefault() {
    final now = DateTime.now();
    return ChapelProgramme(
      id: 'default-sunday-service',
      name: 'Sunday Chapel Service',
      generalNotes: 'Welcome the congregation warmly. Ensure media projection is synchronised with the choir.',
      createdAt: now,
      updatedAt: now,
      isTemplate: false,
      events: const [
        ChapelEvent(
          id: 'evt-1',
          title: 'Opening Prayer',
          description: 'Invocation and welcome',
          durationSeconds: 300, // 5 min
          notes: 'Remember to welcome the congregation and introduce the prayer leader.',
          order: 0,
          status: EventStatus.upcoming,
        ),
        ChapelEvent(
          id: 'evt-2',
          title: 'Praise and Worship',
          description: 'Congregational singing',
          durationSeconds: 900, // 15 min
          notes: 'Assist choir with mic levels if needed.',
          order: 1,
          status: EventStatus.upcoming,
        ),
        ChapelEvent(
          id: 'evt-3',
          title: 'Scripture Reading',
          description: 'Old & New Testament lessons',
          durationSeconds: 300, // 5 min
          notes: 'Ensure scripture text is queued on the main media screen.',
          order: 2,
          status: EventStatus.upcoming,
        ),
        ChapelEvent(
          id: 'evt-4',
          title: 'Choir Ministration',
          description: 'Special choral presentation',
          durationSeconds: 600, // 10 min
          notes: 'Announce the choir and prepare for next presentation.',
          order: 3,
          status: EventStatus.upcoming,
        ),
        ChapelEvent(
          id: 'evt-5',
          title: 'Special Prayer',
          description: 'Intercessory prayers',
          durationSeconds: 600, // 10 min
          notes: 'Direct focus towards the prayer points provided by pastor.',
          order: 4,
          status: EventStatus.upcoming,
        ),
        ChapelEvent(
          id: 'evt-6',
          title: 'Sermon',
          description: 'Word ministration',
          durationSeconds: 2100, // 35 min
          notes: 'Keep close watch on time. Signal preacher discreetly at 5 mins left.',
          order: 5,
          status: EventStatus.upcoming,
        ),
        ChapelEvent(
          id: 'evt-7',
          title: 'Announcements',
          description: 'Weekly notices & offering',
          durationSeconds: 300, // 5 min
          notes: 'Read upcoming church dates and student notices.',
          order: 6,
          status: EventStatus.upcoming,
        ),
        ChapelEvent(
          id: 'evt-8',
          title: 'Closing Prayer & Benediction',
          description: 'Dismissal',
          durationSeconds: 300, // 5 min
          notes: 'Closing blessing and dismissal.',
          order: 7,
          status: EventStatus.upcoming,
        ),
      ],
    );
  }
}
