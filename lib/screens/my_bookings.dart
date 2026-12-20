import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/helpers.dart';
import '../data/booking_model.dart';
import '../providers/booking_provider.dart';
import '../widgets/booking_card.dart';
import '../widgets/common_widgets.dart';

/// USER: see my bookings and their status. Pending bookings can be cancelled.
class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  Future<void> _cancel(BuildContext context, WidgetRef ref, Booking b) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Cancel booking',
      message: 'Cancel your trip to ${b.placeName}?',
      confirmText: 'Cancel booking',
    );
    if (!confirmed) return;
    try {
      await ref.read(bookingRepositoryProvider).deleteBooking(b);
      if (context.mounted) showMessage(context, 'Booking cancelled');
    } catch (error) {
      if (context.mounted) showMessage(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myBookingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: bookingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(myBookingsProvider),
        ),
        data: (bookings) {
          if (bookings.isEmpty) {
            return const Center(
              child: EmptyView(
                icon: Icons.event_busy,
                message: 'No bookings yet.\n'
                    'Go to Budget, calculate your trip and tap "Book this trip".',
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
              return BookingCard(
                booking: booking,
                actions: [
                  if (booking.status == Booking.pending)
                    TextButton.icon(
                      onPressed: () => _cancel(context, ref, booking),
                      icon: const Icon(Icons.close, color: Colors.red),
                      label: const Text('Cancel'),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
