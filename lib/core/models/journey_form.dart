import 'package:smartbus/core/models/place.dart';
import 'package:smartbus/core/utils/formatters.dart';

class JourneyForm {
  const JourneyForm({this.from, this.to, required this.date});
  final Place? from;
  final Place? to;
  final DateTime date;

  bool get complete => from != null && to != null;
  String get dateYmd => Fmt.ymd(date);

  JourneyForm copyWith({Place? from, Place? to, DateTime? date, bool clearFrom = false, bool clearTo = false}) =>
      JourneyForm(
        from: clearFrom ? null : (from ?? this.from),
        to: clearTo ? null : (to ?? this.to),
        date: date ?? this.date,
      );
}
