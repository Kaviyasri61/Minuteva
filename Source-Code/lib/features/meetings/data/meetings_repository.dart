import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../models/action_item.dart';
import '../models/meeting.dart';

class MeetingsRepository {
  Future<List<Meeting>> loadMeetings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.meetingsStorageKey);
    if (raw == null || raw.isEmpty) {
      final seeded = seedMeetings();
      await saveMeetings(seeded);
      return seeded;
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => Meeting.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveMeetings(List<Meeting> meetings) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(meetings.map((m) => m.toJson()).toList());
    await prefs.setString(AppConstants.meetingsStorageKey, encoded);
  }

  Future<List<Meeting>> resetToSampleData() async {
    final seeded = seedMeetings();
    await saveMeetings(seeded);
    return seeded;
  }

  static List<Meeting> seedMeetings() {
    return const [
      Meeting(
        id: 'm-1',
        title: '[Sample] Annual Community Budget Review',
        date: '2026-12-20',
        time: '18:30',
        location: 'Oakwood Community Hall',
        category: 'Finance',
        status: MeetingStatus.finalized,
        attendees: [
          'Ananya Rao',
          'David Chen',
          'Meera Nair',
          'Robert Alvarez',
          'Priya Sharma',
        ],
        agendaItems: [
          'Review Q4 maintenance expenditure',
          'Proposed solar lighting upgrade for walkways',
          'Annual reserve fund allocation',
        ],
        summary:
            'The committee reviewed the Q4 financial statement and confirmed a 6% surplus. Members discussed prioritizing pathway solar lights and setting aside funds for playground resurfacing next spring.',
        decisions: [
          'Approved \$12,500 budget for pathway solar lighting.',
          'Allocated 15% of surplus to the emergency reserve fund.',
        ],
        actionItems: [
          ActionItem(
            id: 'a-101',
            title: 'Collect three vendor quotes for solar pathway lights',
            assignee: 'David Chen',
            dueDate: '2027-01-10',
            isCompleted: false,
          ),
          ActionItem(
            id: 'a-102',
            title: 'Publish approved budget summary on notice board',
            assignee: 'Ananya Rao',
            dueDate: '2026-12-28',
            isCompleted: true,
          ),
        ],
      ),
      Meeting(
        id: 'm-2',
        title: '[Sample] Winter Maintenance & Safety Walkthrough',
        date: '2026-12-27',
        time: '10:00',
        location: 'North Gate Pavilion',
        category: 'Safety',
        status: MeetingStatus.draft,
        attendees: [
          'Robert Alvarez',
          'Karthik Menon',
          'Elena Brooks',
          'Suresh Patel',
        ],
        agendaItems: [
          'Drainage inspection near Block B',
          'Streetlight outages and repair timeline',
          'Emergency contact signage update',
        ],
        summary:
            'A walkthrough of common areas identified two clogged storm drains near Block B and three dim streetlights along the east lane. The facilities team committed to completing repairs before the next rain.',
        decisions: [
          'Schedule storm drain clearing for first week of January.',
          'Replace faded emergency contact signs at all four gates.',
        ],
        actionItems: [
          ActionItem(
            id: 'a-201',
            title: 'Book plumbing crew for Block B drainage clearing',
            assignee: 'Karthik Menon',
            dueDate: '2027-01-05',
            isCompleted: false,
          ),
          ActionItem(
            id: 'a-202',
            title: 'Order weatherproof emergency signage',
            assignee: 'Elena Brooks',
            dueDate: '2027-01-12',
            isCompleted: false,
          ),
        ],
      ),
      Meeting(
        id: 'm-3',
        title: '[Sample] New Year Cultural Evening Planning',
        date: '2026-12-29',
        time: '19:00',
        location: 'Clubhouse Room 2',
        category: 'Events',
        status: MeetingStatus.finalized,
        attendees: [
          'Meera Nair',
          'Priya Sharma',
          'Hannah Kim',
          'Omar Farooq',
        ],
        agendaItems: [
          'Stage and sound system booking',
          'Volunteer duty roster',
          'Refreshments and waste-free serving plan',
        ],
        summary:
            'Finalized the event schedule for the community gathering. Volunteers agreed to use reusable plates and set up dedicated recycling bins near the courtyard.',
        decisions: [
          'Event runs from 18:00 to 21:30 in the central courtyard.',
          'Zero single-use plastics policy approved for refreshments.',
        ],
        actionItems: [
          ActionItem(
            id: 'a-301',
            title: 'Confirm acoustic sound check slot with DJ',
            assignee: 'Omar Farooq',
            dueDate: '2026-12-31',
            isCompleted: true,
          ),
          ActionItem(
            id: 'a-302',
            title: 'Share volunteer shift sheet in community group',
            assignee: 'Hannah Kim',
            dueDate: '2026-12-30',
            isCompleted: false,
          ),
        ],
      ),
    ];
  }
}
