import 'package:flutter_test/flutter_test.dart';
import 'package:partner_app/features/referee_booking/application/booking_bloc.dart';

void main() {
  group('bookingTimeOptions', () {
    test('starts from the next half-hour boundary, never the past', () {
      final times = bookingTimeOptions(DateTime(2026, 12, 20, 21, 10));
      expect(times.first, '9:30 PM');
      expect(times[1], '10:00 PM');
      expect(times, hasLength(5)); // 9:30 PM .. 11:30 PM, same day only
    });

    test('exact half-hour keeps the current time as first slot', () {
      final times = bookingTimeOptions(DateTime(2026, 12, 20, 21, 30));
      expect(times.first, '9:30 PM');
    });

    test('never crosses into the next day for today', () {
      final times = bookingTimeOptions(DateTime(2026, 12, 20, 23, 10));
      expect(times, ['11:30 PM']);
    });

    test('future dates list the day from 06:00', () {
      final times = bookingTimeOptions(
        DateTime(2026, 12, 20, 21, 10),
        sameDay: false,
      );
      expect(times.first, '6:00 AM');
      expect(times, hasLength(8));
    });
  });

  group('durationMinutesFor', () {
    test('parses 30-minute steps', () {
      expect(
          BookingBloc.durationMinutesFor('30 Mins', ScheduleMode.hourly), 30);
      expect(BookingBloc.durationMinutesFor('1 Hour', ScheduleMode.hourly), 60);
      expect(
          BookingBloc.durationMinutesFor('1 Hour 30 Mins', ScheduleMode.hourly),
          90);
      expect(
          BookingBloc.durationMinutesFor('2 Hours', ScheduleMode.hourly), 120);
    });

    test('daily is a full 8-hour block', () {
      expect(
          BookingBloc.durationMinutesFor('30 Mins', ScheduleMode.daily), 480);
    });
  });
}
