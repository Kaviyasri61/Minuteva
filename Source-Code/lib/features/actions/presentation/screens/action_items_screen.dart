import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/empty_state.dart';
import '../../meetings/presentation/meetings_controller.dart';
import '../../meetings/presentation/screens/meeting_detail_screen.dart';

enum _ActionFilter { all, pending, completed }

class ActionItemsScreen extends StatefulWidget {
  const ActionItemsScreen({
    super.key,
    required this.controller,
  });

  final MeetingsController controller;

  @override
  State<ActionItemsScreen> createState() => _ActionItemsScreenState();
}

class _ActionItemsScreenState extends State<ActionItemsScreen> {
  _ActionFilter _filter = _ActionFilter.all;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final allItems = widget.controller.allActionItems;
        final visibleItems = switch (_filter) {
          _ActionFilter.all => allItems,
          _ActionFilter.pending =>
            allItems.where((e) => !e.item.isCompleted).toList(),
          _ActionFilter.completed =>
            allItems.where((e) => e.item.isCompleted).toList(),
        };

        return Scaffold(
          appBar: AppBar(
            title: const Text('Action Items'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SegmentedButton<_ActionFilter>(
                  segments: const [
                    ButtonSegment(value: _ActionFilter.all, label: Text('All')),
                    ButtonSegment(
                      value: _ActionFilter.pending,
                      label: Text('Pending'),
                    ),
                    ButtonSegment(
                      value: _ActionFilter.completed,
                      label: Text('Done'),
                    ),
                  ],
                  selected: {_filter},
                  onSelectionChanged: (selection) {
                    setState(() => _filter = selection.first);
                  },
                ),
              ),
              Expanded(
                child: visibleItems.isEmpty
                    ? const EmptyState(
                        icon: Icons.task_alt_outlined,
                        title: 'No action items here',
                        message:
                            'Follow-up tasks from your community meetings will appear here.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: visibleItems.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final entry = visibleItems[index];
                          final item = entry.item;
                          return Card(
                            child: CheckboxListTile(
                              value: item.isCompleted,
                              onChanged: (_) => widget.controller
                                  .toggleActionItem(entry.meetingId, item.id),
                              title: Text(
                                item.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  decoration: item.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Text(
                                '${item.assignee} • Due ${item.dueDate}\nFrom: ${entry.meetingTitle}',
                              ),
                              isThreeLine: true,
                              secondary: IconButton(
                                tooltip: 'Open meeting',
                                icon: const Icon(Icons.open_in_new, size: 18),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => MeetingDetailScreen(
                                        controller: widget.controller,
                                        meetingId: entry.meetingId,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
