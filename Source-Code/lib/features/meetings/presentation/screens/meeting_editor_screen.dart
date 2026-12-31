import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../models/action_item.dart';
import '../../models/meeting.dart';
import '../meetings_controller.dart';

class MeetingEditorScreen extends StatefulWidget {
  const MeetingEditorScreen({
    super.key,
    required this.controller,
    this.existingMeeting,
  });

  final MeetingsController controller;
  final Meeting? existingMeeting;

  @override
  State<MeetingEditorScreen> createState() => _MeetingEditorScreenState();
}

class _MeetingEditorScreenState extends State<MeetingEditorScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _dateController;
  late final TextEditingController _timeController;
  late final TextEditingController _locationController;
  late final TextEditingController _attendeesController;
  late final TextEditingController _agendaController;
  late final TextEditingController _summaryController;
  late final TextEditingController _decisionsController;

  late String _category;
  late MeetingStatus _status;
  late List<ActionItem> _actionItems;

  bool get _isEditing => widget.existingMeeting != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingMeeting;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _dateController = TextEditingController(
      text: existing?.date ?? '2026-12-31',
    );
    _timeController = TextEditingController(
      text: existing?.time ?? '18:00',
    );
    _locationController = TextEditingController(text: existing?.location ?? '');
    _attendeesController = TextEditingController(
      text: existing?.attendees.join(', ') ?? '',
    );
    _agendaController = TextEditingController(
      text: existing?.agendaItems.join('\n') ?? '',
    );
    _summaryController = TextEditingController(text: existing?.summary ?? '');
    _decisionsController = TextEditingController(
      text: existing?.decisions.join('\n') ?? '',
    );
    _category = existing?.category ?? AppConstants.meetingCategories.first;
    _status = existing?.status ?? MeetingStatus.draft;
    _actionItems = List<ActionItem>.from(existing?.actionItems ?? []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _locationController.dispose();
    _attendeesController.dispose();
    _agendaController.dispose();
    _summaryController.dispose();
    _decisionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Minutes' : 'New Meeting Minutes'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Meeting Title',
                hintText: 'e.g., Monthly Committee Sync',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _dateController,
                    decoration: const InputDecoration(
                      labelText: 'Date (YYYY-MM-DD)',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _timeController,
                    decoration: const InputDecoration(
                      labelText: 'Time (HH:MM)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Location',
                hintText: 'e.g., Community Hall Room A',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [
                      for (final cat in AppConstants.meetingCategories)
                        DropdownMenuItem(value: cat, child: Text(cat)),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _category = value);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<MeetingStatus>(
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(
                        value: MeetingStatus.draft,
                        child: Text('Draft'),
                      ),
                      DropdownMenuItem(
                        value: MeetingStatus.finalized,
                        child: Text('Finalized'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _status = value);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _attendeesController,
              decoration: const InputDecoration(
                labelText: 'Attendees (comma-separated)',
                hintText: 'Ananya Rao, David Chen, Meera Nair',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _summaryController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Summary',
                hintText: 'Brief summary of what was discussed...',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _agendaController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Agenda Items (one per line)',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _decisionsController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Key Decisions (one per line)',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'Action Items',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _addActionItemDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
            if (_actionItems.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No action items added yet.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              for (var i = 0; i < _actionItems.length; i++)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(_actionItems[i].title),
                    subtitle: Text(
                      '${_actionItems[i].assignee} • Due ${_actionItems[i].dueDate}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        setState(() => _actionItems.removeAt(i));
                      },
                    ),
                  ),
                ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_isEditing ? 'Update Minutes' : 'Save Minutes'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addActionItemDialog() async {
    final titleCtrl = TextEditingController();
    final assigneeCtrl = TextEditingController();
    final dueCtrl = TextEditingController(text: '2027-01-15');

    final added = await showDialog<ActionItem>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Action Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Task'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: assigneeCtrl,
              decoration: const InputDecoration(labelText: 'Assignee'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: dueCtrl,
              decoration: const InputDecoration(labelText: 'Due Date'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final title = titleCtrl.text.trim();
              if (title.isEmpty) return;
              Navigator.of(context).pop(
                ActionItem(
                  id: 'a-${DateTime.now().millisecondsSinceEpoch}',
                  title: title,
                  assignee: assigneeCtrl.text.trim().isEmpty
                      ? 'Unassigned'
                      : assigneeCtrl.text.trim(),
                  dueDate: dueCtrl.text.trim(),
                ),
              );
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (added != null) {
      setState(() => _actionItems.add(added));
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final attendees = _attendeesController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final agenda = _agendaController.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final decisions = _decisionsController.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final meeting = Meeting(
      id: widget.existingMeeting?.id ??
          'm-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      date: _dateController.text.trim(),
      time: _timeController.text.trim(),
      location: _locationController.text.trim().isEmpty
          ? 'Community Hall'
          : _locationController.text.trim(),
      category: _category,
      attendees: attendees,
      agendaItems: agenda,
      summary: _summaryController.text.trim(),
      decisions: decisions,
      actionItems: _actionItems,
      status: _status,
    );

    if (_isEditing) {
      await widget.controller.updateMeeting(meeting);
    } else {
      await widget.controller.addMeeting(meeting);
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }
}
