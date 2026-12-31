import 'package:material_ui/material_ui.dart';

import '../../../../core/services/pdf_export_service.dart';
import '../../models/meeting.dart';
import '../meetings_controller.dart';
import 'meeting_editor_screen.dart';

class MeetingDetailScreen extends StatelessWidget {
  const MeetingDetailScreen({
    super.key,
    required this.controller,
    required this.meetingId,
    this.isSecretary = true,
  });

  final MeetingsController controller;
  final String meetingId;
  final bool isSecretary;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final meeting = controller.getById(meetingId);
        if (meeting == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Meeting not found.')),
          );
        }

        final theme = Theme.of(context);
        final isFinalized = meeting.status == MeetingStatus.finalized;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Minutes Details'),
            actions: [
              IconButton(
                tooltip: 'Export / Share PDF',
                icon: const Icon(Icons.picture_as_pdf_outlined),
                onPressed: () {
                  final text = const PdfExportService().buildPrintableMinutes(meeting);
                  showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Export Minutes'),
                      content: SingleChildScrollView(
                        child: SelectableText(
                          text,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
              ),
              if (isSecretary) ...[
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => MeetingEditorScreen(
                          controller: controller,
                          existingMeeting: meeting,
                        ),
                      ),
                    );
                  },
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(context, meeting),
                ),
              ],
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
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
                          Chip(
                            avatar: Icon(
                              isFinalized ? Icons.verified : Icons.edit_note,
                              size: 16,
                            ),
                            label: Text(isFinalized ? 'Finalized' : 'Draft'),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        meeting.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _MetaRow(icon: Icons.calendar_today_outlined, text: '${meeting.date} at ${meeting.time}'),
                      const SizedBox(height: 6),
                      _MetaRow(icon: Icons.location_on_outlined, text: meeting.location),
                      const SizedBox(height: 6),
                      _MetaRow(
                        icon: Icons.people_outline,
                        text: '${meeting.attendees.length} attendees',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Summary',
                icon: Icons.notes_outlined,
                child: Text(
                  meeting.summary.isEmpty ? 'No summary recorded.' : meeting.summary,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 12),
              if (meeting.agendaItems.isNotEmpty) ...[
                _SectionCard(
                  title: 'Agenda Items',
                  icon: Icons.list_alt_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final item in meeting.agendaItems)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('•  '),
                              Expanded(child: Text(item)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (meeting.decisions.isNotEmpty) ...[
                _SectionCard(
                  title: 'Key Decisions',
                  icon: Icons.gavel_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final decision in meeting.decisions)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.check, size: 18, color: theme.colorScheme.primary),
                              const SizedBox(width: 8),
                              Expanded(child: Text(decision)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _SectionCard(
                title: 'Action Items (${meeting.actionItems.length})',
                icon: Icons.task_alt_outlined,
                child: meeting.actionItems.isEmpty
                    ? Text(
                        'No action items assigned.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    : Column(
                        children: [
                          for (final item in meeting.actionItems)
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              value: item.isCompleted,
                              onChanged: (_) =>
                                  controller.toggleActionItem(meeting.id, item.id),
                              title: Text(
                                item.title,
                                style: TextStyle(
                                  decoration: item.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Text('${item.assignee} • Due ${item.dueDate}'),
                            ),
                        ],
                      ),
              ),
              if (meeting.attendees.isNotEmpty) ...[
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'Attendees',
                  icon: Icons.groups_outlined,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final person in meeting.attendees)
                        Chip(
                          avatar: const Icon(Icons.person_outline, size: 16),
                          label: Text(person),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Meeting meeting) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Meeting Minutes?'),
        content: Text('Are you sure you want to delete "${meeting.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await controller.deleteMeeting(meeting.id);
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
