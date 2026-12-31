import 'package:flutter_test/flutter_test.dart';
import 'package:minuteva/core/services/pdf_export_service.dart';
import 'package:minuteva/features/meetings/data/meetings_repository.dart';
import 'package:minuteva/features/meetings/models/meeting.dart';

void main() {
  group('Meeting model', () {
    test('round-trips through JSON cleanly', () {
      final sample = MeetingsRepository.seedMeetings().first;
      final restored = Meeting.fromJson(sample.toJson());

      expect(restored.id, sample.id);
      expect(restored.title, sample.title);
      expect(restored.category, sample.category);
      expect(restored.status, sample.status);
      expect(restored.actionItems.length, sample.actionItems.length);
    });
  });

  group('PdfExportService', () {
    test('includes title, category, venue, and decisions', () {
      final sample = MeetingsRepository.seedMeetings().first;
      final output = const PdfExportService().buildPrintableMinutes(sample);

      expect(output, contains('MINUTEVA'));
      expect(output, contains(sample.title));
      expect(output, contains(sample.category));
      expect(output, contains(sample.location));
      expect(output, contains('DECISIONS'));
    });
  });
}
