import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartbus/core/models/booking_draft.dart';

class BookingDraftController extends Notifier<BookingDraft?> {
  @override
  BookingDraft? build() => null;

  void start(BookingDraft d) => state = d;
  void update(BookingDraft d) => state = d;
  void clear() => state = null;
}

final bookingDraftProvider =
    NotifierProvider<BookingDraftController, BookingDraft?>(BookingDraftController.new);
