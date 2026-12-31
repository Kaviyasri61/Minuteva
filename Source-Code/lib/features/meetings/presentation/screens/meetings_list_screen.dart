import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../models/meeting.dart';
import '../meetings_controller.dart';
import 'meeting_detail_screen.dart';
import 'meeting_editor_screen.dart';

class MeetingsListScreen extends StatelessWidget {
  const MeetingsListScreen({
    super.key,
    required this.controller,
    this.isSecretary = true,
  });

  final MeetingsController controller;
  final bool isSecretary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = ['All', ...AppConstants.meetingCategories];

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final meetings = controller.filteredMeetings;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Meeting Minutes'),
            actions: [
              if (controller.hasDateFilter)
                IconButton(
                  tooltip: 'Clear date filter',
                  icon: const Icon(Icons.filter_alt_off_outlined),
                  onPressed: controller.clearDateRange,
                ),
              IconButton(
                tooltip: 'Filter by date range',
                icon: Icon(
                  controller.hasDateFilter
                      ? Icons.date_range
                      : Icons.date_range_outlined,
                ),
                onPressed: () async {
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) {
                    controller.setDateRange(picked.start, picked.end);
                  }
                },
              ),
            ],
          ),
          floatingActionButton: isSecretary
              ? FloatingActionButton.extended(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => MeetingEditorScreen(controller: controller),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('New Minutes'),
                )
              : null,
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  onChanged: controller.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Search meetings, locations, or attendees...',
                    prefixIcon: const Icon(Icons.search),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final selected = controller.selectedCategory == category;
                    return FilterChip(
                      label: Text(category),
                      selected: selected,
                      onSelected: (_) => controller.setCategoryFilter(category),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: meetings.isEmpty
                    ? EmptyState(
                        icon: Icons.event_note_outlined,
                        title: 'No meetings found',
                        message: controller.searchQuery.isNotEmpty ||
                                controller.selectedCategory != 'All'
                            ? 'Try adjusting your search or category filter.'
                            : 'Record your first community meeting minutes to get started.',
                        actionLabel: 'Create Minutes',
                        onAction: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => MeetingEditorScreen(controller: controller),
                            ),
                          );
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: meetings.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final meeting = meetings[index];
                          return _MeetingCard(
                            meeting: meeting,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => MeetingDetailScreen(
                                    controller: controller,
                                    meetingId: meeting.id,
                                    isSecretary: isSecretary,
                                  ),
                                ),
                              );
                            },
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

class _MeetingCard extends StatelessWidget {
  const _MeetingCard({
    required this.meeting,
    required this.onTap,
  });

  final Meeting meeting;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isFinalized = meeting.status == MeetingStatus.finalized;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      meeting.category,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    isFinalized ? Icons.verified_outlined : Icons.edit_note_outlined,
                    size: 16,
                    color: isFinalized
                        ? theme.colorScheme.primary
                        : theme.colorScheme.tertiary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isFinalized ? 'Finalized' : 'Draft',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isFinalized
                          ? theme.colorScheme.primary
                          : theme.colorScheme.tertiary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                meeting.title,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(
                meeting.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 14, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(
                    '${meeting.date} • ${meeting.time}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.check_circle_outline,
                      size: 14, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(
                    '${meeting.openActionCount} open',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
