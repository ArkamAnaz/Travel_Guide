import 'package:flutter_test/flutter_test.dart';
import 'package:travel_guide/core/helpers.dart';
import 'package:travel_guide/data/place_model.dart';

/// Unit tests - run with:  flutter test
void main() {
  group('Price formatting', () {
    test('adds Rs. and commas', () {
      expect(formatRs(60000), 'Rs. 60,000');
      expect(formatRs(500), 'Rs. 500');
      expect(formatRs(1250000), 'Rs. 1,250,000');
    });

    test('price 0 shows Free', () {
      expect(priceText(0), 'Free');
    });
  });

  group('Place JSON', () {
    test('fromJson reads API data', () {
      final place = Place.fromJson({
        'name': 'Sigiriya',
        'location': 'Matale District',
        'imageUrl': 'https://i.ibb.co/x/sigiriya.jpg',
        'ticketPrice': 9000,
        'description': 'Ancient rock fortress.',
        'bestTime': 'January - April',
      }, id: 'abc123');
      expect(place.id, 'abc123');
      expect(place.name, 'Sigiriya');
      expect(place.ticketPrice, 9000);
      expect(place.isPending, false);
    });

    test('toJson does not send the id', () {
      const place = Place(
        id: '5',
        name: 'Ella',
        location: 'Badulla District',
        imageUrl: '',
        ticketPrice: 0,
        description: 'Hill country town.',
        bestTime: 'January - March',
      );
      expect(place.toJson().containsKey('id'), false);
    });
  });

  test('Budget example: 3 days x 4 persons x Rs. 5,000 = Rs. 60,000', () {
    expect(formatRs(3 * 4 * 5000.0), 'Rs. 60,000');
  });

  test('Budget with Sigiriya tickets: Rs. 60,000 + 4 x Rs. 10,500', () {
    const dailyCost = 3 * 4 * 5000.0;
    const ticketCost = 4 * 10500.0;
    expect(formatRs(dailyCost + ticketCost), 'Rs. 102,000');
  });
}
