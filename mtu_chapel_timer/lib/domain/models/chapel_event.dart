import 'timer_state.dart';
import '../../core/utils/time_formatter.dart';

/// Represents a distinct event/activity within a chapel service programme.
class ChapelEvent {
  final String id;
  final String title;
  final String description;
  final int durationSeconds;
  final String notes;
  final int order;
  final EventStatus status;

  const ChapelEvent({
    required this.id,
    required this.title,
    this.description = '',
    required this.durationSeconds,
    this.notes = '',
    this.order = 0,
    this.status = EventStatus.upcoming,
  });

  /// Formatted allocated duration (e.g. "00:05:00")
  String get formattedDuration => TimeFormatter.formatSecondsToHms(durationSeconds);

  /// Human-friendly duration (e.g. "5 mins")
  String get readableDuration => TimeFormatter.formatHumanReadable(durationSeconds);

  ChapelEvent copyWith({
    String? id,
    String? title,
    String? description,
    int? durationSeconds,
    String? notes,
    int? order,
    EventStatus? status,
  }) {
    return ChapelEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      notes: notes ?? this.notes,
      order: order ?? this.order,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'durationSeconds': durationSeconds,
      'notes': notes,
      'order': order,
      'status': status.name,
    };
  }

  factory ChapelEvent.fromJson(Map<String, dynamic> json) {
    return ChapelEvent(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled Activity',
      description: json['description'] as String? ?? '',
      durationSeconds: json['durationSeconds'] as int? ?? 300,
      notes: json['notes'] as String? ?? '',
      order: json['order'] as int? ?? 0,
      status: EventStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => EventStatus.upcoming,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChapelEvent &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          durationSeconds == other.durationSeconds &&
          notes == other.notes &&
          order == other.order &&
          status == other.status;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      description.hashCode ^
      durationSeconds.hashCode ^
      notes.hashCode ^
      order.hashCode ^
      status.hashCode;
}
