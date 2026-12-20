import 'package:material_ui/material_ui.dart';

import '../core/helpers.dart';
import '../data/booking_model.dart';
import 'place_card.dart';

/// CUSTOM COMPONENT: one booking with a coloured status tag.
/// `actions` = buttons shown at the bottom (Accept/Reject or Cancel).
class BookingCard extends StatelessWidget {
  final Booking booking;
  final bool showUserName;
  final List<Widget> actions;

  const BookingCard({
    super.key,
    required this.booking,
    this.showUserName = false,
    this.actions = const [],
  });

  Color get _statusColor {
    switch (booking.status) {
      case Booking.accepted:
        return Colors.green;
      case Booking.rejected:
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final date = DateTime.fromMillisecondsSinceEpoch(booking.createdAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.placeName,
                    style: textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                InfoTag(text: booking.status, color: _statusColor),
              ],
            ),
            const SizedBox(height: 6),
            if (showUserName) Text('Booked by: ${booking.userName}'),
            Text('${booking.days} days  -  ${booking.persons} persons'),
            Text('Booked on: ${date.day}/${date.month}/${date.year}',
                style: textTheme.bodySmall),
            const SizedBox(height: 6),
            Text(
              'Total: ${formatRs(booking.total)}',
              style: textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
