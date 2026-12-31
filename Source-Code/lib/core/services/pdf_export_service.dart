import '../../features/meetings/models/meeting.dart';

class PdfExportService {
  const PdfExportService();

  /// Generates a clean, printable meeting minutes document payload.
  /// Wire this output to the `pdf` and `share_plus` packages to export & share as a PDF file.
  String buildPrintableMinutes(Meeting meeting) {
    final buffer = StringBuffer()
      ..writeln('MINUTEVA — COMMUNITY MEETING MINUTES')
      ..writeln('====================================')
      ..writeln('Title: ${meeting.title}')
      ..writeln('Category: ${meeting.category}')
      ..writeln('Status: ${meeting.status.name.toUpperCase()}')
      ..writeln('Date & Time: ${meeting.date} at ${meeting.time}')
      ..writeln('Venue: ${meeting.location}')
      ..writeln('Attendees: ${meeting.attendees.join(', ')}')
      ..writeln()
      ..writeln('SUMMARY / DISCUSSION')
      ..writeln(meeting.summary.isEmpty ? 'None recorded.' : meeting.summary)
      ..writeln();

    if (meeting.agendaItems.isNotEmpty) {
      buffer.writeln('AGENDA');
      for (final item in meeting.agendaItems) {
        buffer.writeln('  - $item');
      }
      buffer.writeln();
    }

    if (meeting.decisions.isNotEmpty) {
      buffer.writeln('DECISIONS');
      for (final decision in meeting.decisions) {
        buffer.writeln('  - $decision');
      }
      buffer.writeln();
    }

    if (meeting.actionItems.isNotEmpty) {
      buffer.writeln('ACTION ITEMS');
      for (final item in meeting.actionItems) {
        final mark = item.isCompleted ? '[x]' : '[ ]';
        buffer.writeln(
          '  $mark ${item.title} (${item.assignee}, due ${item.dueDate})',
        );
      }
    }

    return buffer.toString();
  }
}
