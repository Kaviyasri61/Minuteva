import 'package:flutter_test/flutter_test.dart';
import 'package:minuteva/features/meetings/models/upcoming_meeting.dart';

void main() {
  group('UpcomingMeeting model', () {
    test('round-trips through JSON cleanly', () {
      const meeting = UpcomingMeeting(
        id: 'u-1',
        title: 'Water Tank Cleaning',
        date: '2027-01-06',
        time: '10:30',
        venue: 'Community Hall',
        category: 'Water',
        agendaSummary: 'Confirm water shutoff schedule.',
      );

      final restored = UpcomingMeeting.fromJson(meeting.toJson());

      expect(restored.id, meeting.id);
      expect(restored.title, meeting.title);
      expect(restored.date, meeting.date);
      expect(restored.time, meeting.time);
      expect(restored.venue, meeting.venue);
      expect(restored.category, meeting.category);
      expect(restored.agendaSummary, meeting.agendaSummary);
    });
  });
}
