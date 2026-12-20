import 'place_model.dart';

/// The 6 starting places. Admin can add them with one button,
/// then use Edit to paste the ImgBB image links.
/// Ticket prices are sample values - check and change them.
const List<Place> samplePlaces = [
  Place(
    name: 'Sigiriya',
    location: 'Matale District',
    imageUrl: '',
    ticketPrice: 10500,
    description:
        'Sigiriya is an ancient rock fortress built by King Kashyapa in the '
        '5th century. You climb about 1,200 steps past the famous frescoes and '
        'the Lion\'s Paw. The view from the top is one of the best in Sri Lanka.',
    bestTime: 'January - April (go early morning)',
  ),
  Place(
    name: 'Ella',
    location: 'Badulla District',
    imageUrl: '',
    ticketPrice: 0,
    description:
        'Ella is a small hill country town with green tea estates and cool '
        'weather. Visit the Nine Arch Bridge, Little Adam\'s Peak and Ravana '
        'Falls. The train ride from Kandy to Ella is famous all over the world.',
    bestTime: 'January - March',
  ),
  Place(
    name: 'Mirissa',
    location: 'Matara District',
    imageUrl: '',
    ticketPrice: 18000,
    description:
        'Mirissa is a calm beach on the south coast, great for swimming and '
        'surfing. It is one of the best places in the world to see blue '
        'whales. The price shown is for a whale watching boat trip.',
    bestTime: 'November - April',
  ),
  Place(
    name: 'Kandy',
    location: 'Kandy District',
    imageUrl: '',
    ticketPrice: 2000,
    description:
        'Kandy is the last royal capital of Sri Lanka, built around a '
        'beautiful lake. The Temple of the Sacred Tooth Relic is a UNESCO '
        'World Heritage Site. In July or August you can see the Esala Perahera.',
    bestTime: 'January - April, July - August for the Perahera',
  ),
  Place(
    name: 'Galle',
    location: 'Galle District',
    imageUrl: '',
    ticketPrice: 0,
    description:
        'Galle Fort was built by the Portuguese and later made stronger by the '
        'Dutch. Inside you can walk on the old walls, see the lighthouse and '
        'visit small cafes and shops. Sunset on the fort walls is beautiful.',
    bestTime: 'December - March',
  ),
  Place(
    name: 'Nuwara Eliya',
    location: 'Nuwara Eliya District',
    imageUrl: '',
    ticketPrice: 1500,
    description:
        'Nuwara Eliya is called Little England because of its cold weather and '
        'old British buildings. You can visit Gregory Lake, tea factories and '
        'Victoria Park. Horton Plains and World\'s End are close by.',
    bestTime: 'March - May',
  ),
];
