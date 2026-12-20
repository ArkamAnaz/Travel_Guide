import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/helpers.dart';
import '../data/booking_model.dart';
import '../providers/booking_provider.dart';
import '../widgets/booking_card.dart';
import '../widgets/common_widgets.dart';

/// ADMIN: every booking. Pending ones can be accepted or rejected.
class AdminBookingsScreen extends ConsumerWidget {
  const AdminBookingsScreen({super.key});

  Future<void> _setStatus(
    BuildContext context,
    WidgetRef ref,
    Booking booking,
    String status,
  ) async {
    try {
      // UPDATE (status only)
      final online =
          await ref.read(bookingRepositoryProvider).updateStatus(booking, status);
      if (!context.mounted) return;
      showMessage(
        context,
        online
            ? 'Booking ${status.toLowerCase()}'
            : 'Offline: the change will sync when you are online',
      );
    } catch (error) {
      if (context.mounted) showMessage(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(allBookingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Admin - Bookings')),
      body: bookingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(allBookingsProvider),
        ),
        data: (bookings) {
          if (bookings.isEmpty) {
            return const Center(
              child: EmptyView(
                icon: Icons.receipt_long,
                message: 'No bookings yet.',
              ),
            );
          }
          final pendingCount =
              bookings.where((b) => b.status == Booking.pending).length;

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Text('Total: ${bookings.length}   Pending: $pendingCount'),
              const SizedBox(height: 12),
              for (final booking in bookings)
                BookingCard(
                  booking: booking,
                  showUserName: true,
                  actions: [
                    if (booking.status == Booking.pending) ...[
                      TextButton.icon(
                        onPressed: () => _setStatus(
                            context, ref, booking, Booking.rejected),
                        icon: const Icon(Icons.close, color: Colors.red),
                        label: const Text('Reject'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: () => _setStatus(
                            context, ref, booking, Booking.accepted),
                        icon: const Icon(Icons.check),
                        label: const Text('Accept'),
                      ),
                    ],
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}
