import 'action_item.dart';

enum MeetingStatus {
  draft,
  finalized,
}

class Meeting {
  const Meeting({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.location,
    required this.category,
    required this.attendees,
    required this.agendaItems,
    required this.summary,
    required this.decisions,
    required this.actionItems,
    this.status = MeetingStatus.draft,
  });

  final String id;
  final String title;
  final String date;
  final String time;
  final String location;
  final String category;
  final List<String> attendees;
  final List<String> agendaItems;
  final String summary;
  final List<String> decisions;
  final List<ActionItem> actionItems;
  final MeetingStatus status;

  int get openActionCount => actionItems.where((item) => !item.isCompleted).length;

  Meeting copyWith({
    String? id,
    String? title,
    String? date,
    String? time,
    String? location,
    String? category,
    List<String>? attendees,
    List<String>? agendaItems,
    String? summary,
    List<String>? decisions,
    List<ActionItem>? actionItems,
    MeetingStatus? status,
  }) {
    return Meeting(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      time: time ?? this.time,
      location: location ?? this.location,
      category: category ?? this.category,
      attendees: attendees ?? this.attendees,
      agendaItems: agendaItems ?? this.agendaItems,
      summary: summary ?? this.summary,
      decisions: decisions ?? this.decisions,
      actionItems: actionItems ?? this.actionItems,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'time': time,
      'location': location,
      'category': category,
      'attendees': attendees,
      'agendaItems': agendaItems,
      'summary': summary,
      'decisions': decisions,
      'actionItems': actionItems.map((e) => e.toJson()).toList(),
      'status': status.name,
    };
  }

  factory Meeting.fromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String? ?? 'draft';
    final status = MeetingStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => MeetingStatus.draft,
    );

    return Meeting(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      date: json['date'] as String? ?? '',
      time: json['time'] as String? ?? '',
      location: json['location'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      attendees: (json['attendees'] as List<dynamic>? ?? []).cast<String>(),
      agendaItems: (json['agendaItems'] as List<dynamic>? ?? []).cast<String>(),
      summary: json['summary'] as String? ?? '',
      decisions: (json['decisions'] as List<dynamic>? ?? []).cast<String>(),
      actionItems: (json['actionItems'] as List<dynamic>? ?? [])
          .map((e) => ActionItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      status: status,
    );
  }
}
