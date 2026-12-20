import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/helpers.dart';
import '../data/booking_model.dart';
import '../data/place_model.dart';
import '../providers/app_providers.dart';
import '../providers/booking_provider.dart';
import '../providers/places_provider.dart';
import 'my_bookings.dart';

/// Budget Calculator
///   Daily cost   = days x persons x cost per person per day
///   Ticket cost  = persons x ticket price of the selected place
///   Total        = daily cost + ticket cost
/// Places come from Firebase (or the phone cache when offline).
class BudgetCalculatorScreen extends ConsumerStatefulWidget {
  const BudgetCalculatorScreen({super.key});

  @override
  ConsumerState<BudgetCalculatorScreen> createState() =>
      _BudgetCalculatorScreenState();
}

class _BudgetCalculatorScreenState
    extends ConsumerState<BudgetCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _daysController = TextEditingController();
  final _personsController = TextEditingController();
  final _costController = TextEditingController(text: '5000');

  String? _selectedPlaceId; // id of the chosen place (null = none)

  // Results (null = not calculated yet)
  String? _placeName;
  int _days = 0;
  int _persons = 0;
  bool _isBooking = false;
  double? _dailyTotal;
  double? _ticketTotal;
  double? _total;
  String? _dailyFormula;
  String? _ticketFormula;

  @override
  void dispose() {
    _daysController.dispose();
    _personsController.dispose();
    _costController.dispose();
    super.dispose();
  }

  void _calculate(List<Place> places) {
    FocusScope.of(context).unfocus(); // hide the keyboard
    if (!_formKey.currentState!.validate()) return;

    // Find the chosen place in the list (has the latest ticket price).
    final place = places.firstWhere((p) => p.id == _selectedPlaceId);
    final days = int.parse(_daysController.text.trim());
    final persons = int.parse(_personsController.text.trim());
    final cost = double.parse(_costController.text.trim());

    setState(() {
      _placeName = place.name;
      _days = days;
      _persons = persons;
      _dailyTotal = days * persons * cost;
      _ticketTotal = persons * place.ticketPrice;
      _total = _dailyTotal! + _ticketTotal!;
      _dailyFormula = '$days days x $persons persons x ${formatRs(cost)}';
      _ticketFormula = place.ticketPrice == 0
          ? '${place.name} entry is free'
          : '$persons persons x ${formatRs(place.ticketPrice)} ticket';
    });
  }

  /// Saves the calculated trip as a booking (status: Pending).
  Future<void> _book() async {
    final userName = switch (ref.read(sessionProvider)) {
      AsyncData(:final value) => value?.name ?? 'Guest',
      _ => 'Guest',
    };
    final booking = Booking(
      userName: userName,
      placeName: _placeName!,
      days: _days,
      persons: _persons,
      total: _total!,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    setState(() => _isBooking = true);
    try {
      final online = await ref.read(bookingRepositoryProvider).addBooking(booking);
      if (!mounted) return;
      showMessage(
        context,
        online
            ? 'Booking sent! Waiting for admin to accept.'
            : 'Offline: booking saved and will be sent when you are online.',
      );
      _reset();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
      );
    } catch (error) {
      if (mounted) showMessage(context, error.toString());
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  void _reset() {
    _formKey.currentState!.reset();
    _daysController.clear();
    _personsController.clear();
    _costController.text = '5000';
    setState(() {
      _selectedPlaceId = null;
      _total = null;
    });
  }

  /// Checks that the text is a whole number between 1 and max.
  String? _validateWholeNumber(String? value, String label, int max) {
    if (value == null || value.trim().isEmpty) return 'Please enter $label';
    final number = int.tryParse(value.trim());
    if (number == null) return '$label must be a whole number';
    if (number < 1) return '$label must be at least 1';
    if (number > max) return '$label cannot be more than $max';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Places for the dropdown (empty while loading).
    final places = switch (ref.watch(placesProvider)) {
      AsyncData(:final value) => value.places,
      _ => <Place>[],
    };

    // If the chosen place was deleted by the admin, clear the choice.
    final selectedId = places.any((p) => p.id == _selectedPlaceId)
        ? _selectedPlaceId
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Budget Calculator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Choose a place and find out your trip cost.'),
              const SizedBox(height: 16),

              // 1. Place dropdown (value = place id)
              DropdownButtonFormField<String>(
                key: ValueKey(selectedId ?? 'none'),
                initialValue: selectedId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Place',
                  prefixIcon: Icon(Icons.place),
                  border: OutlineInputBorder(),
                ),
                hint: Text(
                    places.isEmpty ? 'Loading places...' : 'Select a place'),
                items: places
                    .map(
                      (place) => DropdownMenuItem<String>(
                        value: place.id,
                        child: Text(
                          '${place.name}  (ticket ${priceText(place.ticketPrice)})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (id) => setState(() {
                  _selectedPlaceId = id;
                  _total = null; // old result is no longer correct
                }),
                validator: (id) => id == null ? 'Please select a place' : null,
              ),
              const SizedBox(height: 12),

              // 2. Days
              TextFormField(
                controller: _daysController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Number of days',
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _validateWholeNumber(value, 'days', 60),
              ),
              const SizedBox(height: 12),

              // 3. Persons
              TextFormField(
                controller: _personsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Number of persons',
                  prefixIcon: Icon(Icons.group),
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    _validateWholeNumber(value, 'persons', 50),
              ),
              const SizedBox(height: 12),

              // 4. Daily cost (food, hotel, transport)
              TextFormField(
                controller: _costController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Cost per person per day (Rs.)',
                  helperText: 'Food, hotel and transport',
                  prefixIcon: Icon(Icons.payments),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the cost';
                  }
                  final cost = double.tryParse(value.trim());
                  if (cost == null) return 'Cost must be a number';
                  if (cost <= 0) return 'Cost must be more than 0';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _reset,
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: () => _calculate(places),
                      icon: const Icon(Icons.calculate),
                      label: const Text('Calculate'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 5. Result card
              if (_total != null)
                Card(
                  color: colors.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Trip to $_placeName',
                          style: textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const Divider(),
                        _ResultRow(
                          title: 'Daily cost',
                          detail: _dailyFormula!,
                          amount: _dailyTotal!,
                        ),
                        const SizedBox(height: 8),
                        _ResultRow(
                          title: 'Tickets',
                          detail: _ticketFormula!,
                          amount: _ticketTotal!,
                        ),
                        const Divider(),
                        Row(
                          children: [
                            Text('Total', style: textTheme.titleMedium),
                            const Spacer(),
                            Text(
                              formatRs(_total!),
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _isBooking ? null : _book,
                            icon: const Icon(Icons.event_available),
                            label: Text(
                                _isBooking ? 'Booking...' : 'Book this trip'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One line of the result: title + how it was worked out + amount.
class _ResultRow extends StatelessWidget {
  final String title;
  final String detail;
  final double amount;

  const _ResultRow({
    required this.title,
    required this.detail,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(detail, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        Text(formatRs(amount)),
      ],
    );
  }
}
