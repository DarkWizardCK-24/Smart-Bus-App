import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/models/journey_selection.dart';
import 'package:smartbus/core/models/trip.dart';

/// The journey being booked, carried across Trip → Passengers → Review.
class BookingDraft {
  const BookingDraft({
    required this.tripId,
    required this.serviceDate,
    required this.bus,
    required this.routeName,
    required this.boarding,
    required this.destination,
    this.counts = const PassengerCounts(adult: 1),
    this.quote,
  });

  final String tripId;
  final String serviceDate;
  final Bus bus;
  final String routeName;
  final RouteStop boarding;
  final RouteStop destination;
  final PassengerCounts counts;

  /// Last server quote for [counts]; the client never computes totals.
  final FareQuote? quote;

  DateTime? get departAt =>
      boarding.departureAt ?? boarding.scheduledDeparture ?? boarding.scheduledArrival;
  DateTime? get arriveAt =>
      destination.arrivalAt ?? destination.scheduledArrival ?? destination.scheduledDeparture;

  JourneySelection get selection => JourneySelection(
        tripId: tripId,
        boardingStopId: boarding.stop.id,
        destinationStopId: destination.stop.id,
      );

  BookingDraft copyWith({PassengerCounts? counts, FareQuote? quote, bool clearQuote = false}) =>
      BookingDraft(
        tripId: tripId,
        serviceDate: serviceDate,
        bus: bus,
        routeName: routeName,
        boarding: boarding,
        destination: destination,
        counts: counts ?? this.counts,
        quote: clearQuote ? null : (quote ?? this.quote),
      );

  factory BookingDraft.fromSearch(SearchResult r) => BookingDraft(
        tripId: r.tripId,
        serviceDate: r.serviceDate,
        bus: r.bus,
        routeName: r.route.name,
        boarding: r.boarding,
        destination: r.destination,
      );

  factory BookingDraft.fromTrip(Trip t, RouteStop boarding, RouteStop destination) => BookingDraft(
        tripId: t.id,
        serviceDate: t.serviceDate,
        bus: t.bus,
        routeName: t.route.name,
        boarding: boarding,
        destination: destination,
      );
}
