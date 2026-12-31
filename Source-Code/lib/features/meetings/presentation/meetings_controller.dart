import 'package:flutter/foundation.dart';

import '../data/meetings_repository.dart';
import '../models/action_item.dart';
import '../models/meeting.dart';

class ActionItemEntry {
  const ActionItemEntry({
    required this.meetingId,
    required this.meetingTitle,
    required this.item,
  });

  final String meetingId;
  final String meetingTitle;
  final ActionItem item;
}

class MeetingsController extends ChangeNotifier {
  MeetingsController(this._repository);

  final MeetingsRepository _repository;

  List<Meeting> _meetings = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  DateTime? _startDate;
  DateTime? _endDate;

  List<Meeting> get meetings => List.unmodifiable(_meetings);
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  bool get hasDateFilter => _startDate != null && _endDate != null;

  int get totalMeetings => _meetings.length;
  int get finalizedCount =>
      _meetings.where((m) => m.status == MeetingStatus.finalized).length;
  int get draftCount =>
      _meetings.where((m) => m.status == MeetingStatus.draft).length;
  int get openActionsCount => allActionItems.where((e) => !e.item.isCompleted).length;

  List<Meeting> get filteredMeetings {
    final query = _searchQuery.trim().toLowerCase();
    final results = _meetings.where((meeting) {
      final matchesCategory =
          _selectedCategory == 'All' || meeting.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          meeting.title.toLowerCase().contains(query) ||
          meeting.summary.toLowerCase().contains(query) ||
          meeting.location.toLowerCase().contains(query) ||
          meeting.attendees.any((a) => a.toLowerCase().contains(query));
      final matchesDate = _matchesDateRange(meeting.date);
      return matchesCategory && matchesQuery && matchesDate;
    }).toList();
    results.sort((a, b) => b.date.compareTo(a.date));
    return results;
  }

  bool _matchesDateRange(String dateText) {
    if (_startDate == null || _endDate == null) return true;
    final parsed = DateTime.tryParse(dateText);
    if (parsed == null) return true;
    final start = DateTime(_startDate!.year, _startDate!.month, _startDate!.day);
    final end = DateTime(_endDate!.year, _endDate!.month, _endDate!.day, 23, 59, 59);
    return !parsed.isBefore(start) && !parsed.isAfter(end);
  }

  void setDateRange(DateTime? start, DateTime? end) {
    _startDate = start;
    _endDate = end;
    notifyListeners();
  }

  void clearDateRange() {
    _startDate = null;
    _endDate = null;
    notifyListeners();
  }

  List<ActionItemEntry> get allActionItems {
    final entries = <ActionItemEntry>[];
    for (final meeting in _meetings) {
      for (final item in meeting.actionItems) {
        entries.add(
          ActionItemEntry(
            meetingId: meeting.id,
            meetingTitle: meeting.title,
            item: item,
          ),
        );
      }
    }
    return entries;
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    _meetings = await _repository.loadMeetings();
    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Meeting? getById(String id) {
    for (final meeting in _meetings) {
      if (meeting.id == id) return meeting;
    }
    return null;
  }

  Future<void> addMeeting(Meeting meeting) async {
    _meetings = [meeting, ..._meetings];
    await _repository.saveMeetings(_meetings);
    notifyListeners();
  }

  Future<void> updateMeeting(Meeting updated) async {
    _meetings = [
      for (final meeting in _meetings)
        if (meeting.id == updated.id) updated else meeting,
    ];
    await _repository.saveMeetings(_meetings);
    notifyListeners();
  }

  Future<void> deleteMeeting(String id) async {
    _meetings = _meetings.where((m) => m.id != id).toList();
    await _repository.saveMeetings(_meetings);
    notifyListeners();
  }

  Future<void> toggleActionItem(String meetingId, String actionItemId) async {
    _meetings = [
      for (final meeting in _meetings)
        if (meeting.id == meetingId)
          meeting.copyWith(
            actionItems: [
              for (final item in meeting.actionItems)
                if (item.id == actionItemId)
                  item.copyWith(isCompleted: !item.isCompleted)
                else
                  item,
            ],
          )
        else
          meeting,
    ];
    await _repository.saveMeetings(_meetings);
    notifyListeners();
  }

  Future<void> resetSampleData() async {
    _meetings = await _repository.resetToSampleData();
    notifyListeners();
  }
}
