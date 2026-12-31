class UpcomingMeeting {
  const UpcomingMeeting({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.venue,
    required this.category,
    this.agendaSummary = '',
  });

  final String id;
  final String title;
  final String date;
  final String time;
  final String venue;
  final String category;
  final String agendaSummary;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'time': time,
      'venue': venue,
      'category': category,
      'agendaSummary': agendaSummary,
    };
  }

  factory UpcomingMeeting.fromJson(Map<String, dynamic> json) {
    return UpcomingMeeting(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      date: json['date'] as String? ?? '',
      time: json['time'] as String? ?? '',
      venue: json['venue'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      agendaSummary: json['agendaSummary'] as String? ?? '',
    );
  }
}
