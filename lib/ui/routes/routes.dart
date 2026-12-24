class Routes {
  const Routes._();
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';
  static const search = '/search';
  static const busNumber = '/bus-number';
  static const passengers = '/passengers';
  static const review = '/review';
  static const tickets = '/tickets';
  static const profile = '/profile';
  static const notifications = '/notifications';
  static const conductor = '/conductor';

  static String trip(String id, {String? boarding, String? destination,
          bool view = false}) =>
      Uri(path: '/trip/$id', queryParameters: {
        'boarding': ?boarding,
        'destination': ?destination,
        if (view) 'view': '1',
      }).toString();
  static String ticket(String id) => '/ticket/$id';
  static String booking(String id) => '/booking/$id';
  static String bookingSuccess(String ticketId) => '/booking-success/$ticketId';
  static String scan(String tripId) => '/conductor/scan/$tripId';
}
