import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../models/upcoming_meeting.dart';

class UpcomingMeetingsScreen extends StatefulWidget {
  const UpcomingMeetingsScreen({
    super.key,
    required this.isSecretary,
  });

  final bool isSecretary;

  @override
  State<UpcomingMeetingsScreen> createState() => _UpcomingMeetingsScreenState();
}

class _UpcomingMeetingsScreenState extends State<UpcomingMeetingsScreen> {
  final List<UpcomingMeeting> _meetings = [
    const UpcomingMeeting(
      id: 'u-1',
      title: 'Water Tank Cleaning Coordination',
      date: '2027-01-06',
      time: '10:30',
      venue: 'Community Hall',
      category: 'Water',
      agendaSummary: 'Confirm water shutoff schedule and resident notice.',
    ),
    const UpcomingMeeting(
      id: 'u-2',
      title: 'Annual Safety Drill Review',
      date: '2027-01-14',
      time: '18:00',
      venue: 'North Gate Pavilion',
      category: 'Safety',
      agendaSummary: 'Fire extinguisher checks and evacuation route signs.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final sorted = [..._meetings]..sort((a, b) => a.date.compareTo(b.date));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Upcoming Meetings')),
      floatingActionButton: widget.isSecretary
          ? FloatingActionButton.extended(
              onPressed: _scheduleMeeting,
              icon: const Icon(Icons.event_available_outlined),
              label: const Text('Schedule'),
            )
          : null,
      body: sorted.isEmpty
          ? EmptyState(
              icon: Icons.event_outlined,
              title: 'No upcoming meetings',
              message: 'Scheduled community meetings will appear here in date order.',
              actionLabel: widget.isSecretary ? 'Schedule Meeting' : null,
              onAction: widget.isSecretary ? _scheduleMeeting : null,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: sorted.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final meeting = sorted[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Chip(
                              label: Text(meeting.category),
                              visualDensity: VisualDensity.compact,
                            ),
                            const Spacer(),
                            Icon(
                              Icons.notifications_active_outlined,
                              size: 16,
                              color: theme.colorScheme.secondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              meeting.date,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          meeting.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${meeting.time} • ${meeting.venue}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (meeting.agendaSummary.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(meeting.agendaSummary),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _scheduleMeeting() async {
    final titleCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: '2027-01-20');
    final timeCtrl = TextEditingController(text: '18:30');
    final venueCtrl = TextEditingController(text: 'Community Hall');
    final agendaCtrl = TextEditingController();
    String category = AppConstants.meetingCategories.first;

    final created = await showDialog<UpcomingMeeting>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Schedule Meeting'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: dateCtrl,
                  decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: timeCtrl,
                  decoration: const InputDecoration(labelText: 'Time (HH:MM)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: venueCtrl,
                  decoration: const InputDecoration(labelText: 'Venue'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final cat in AppConstants.meetingCategories)
                      DropdownMenuItem(value: cat, child: Text(cat)),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => category = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: agendaCtrl,
                  decoration: const InputDecoration(labelText: 'Agenda Summary'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                Navigator.of(context).pop(
                  UpcomingMeeting(
                    id: 'u-${DateTime.now().millisecondsSinceEpoch}',
                    title: titleCtrl.text.trim(),
                    date: dateCtrl.text.trim(),
                    time: timeCtrl.text.trim(),
                    venue: venueCtrl.text.trim(),
                    category: category,
                    agendaSummary: agendaCtrl.text.trim(),
                  ),
                );
              },
              child: const Text('Schedule'),
            ),
          ],
        ),
      ),
    );

    if (created != null) {
      setState(() => _meetings.add(created));
    }
  }
}
