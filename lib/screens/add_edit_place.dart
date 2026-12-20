import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/helpers.dart';
import '../data/place_model.dart';
import '../providers/app_providers.dart';
import '../widgets/place_image.dart';

/// ADMIN: one form for both Add (place == null) and Edit (place given).
class AddEditPlaceScreen extends ConsumerStatefulWidget {
  final Place? place;

  const AddEditPlaceScreen({super.key, this.place});

  @override
  ConsumerState<AddEditPlaceScreen> createState() => _AddEditPlaceScreenState();
}

class _AddEditPlaceScreenState extends ConsumerState<AddEditPlaceScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _imageUrlController;
  late final TextEditingController _priceController;
  late final TextEditingController _bestTimeController;
  late final TextEditingController _descriptionController;
  bool _isSaving = false;

  bool get _isEditing => widget.place != null;

  @override
  void initState() {
    super.initState();
    // Edit: fill the boxes with the old values. Add: empty boxes.
    final place = widget.place;
    _nameController = TextEditingController(text: place?.name ?? '');
    _locationController = TextEditingController(text: place?.location ?? '');
    _imageUrlController = TextEditingController(text: place?.imageUrl ?? '');
    _priceController = TextEditingController(
        text: place == null ? '' : place.ticketPrice.toStringAsFixed(0));
    _bestTimeController = TextEditingController(text: place?.bestTime ?? '');
    _descriptionController =
        TextEditingController(text: place?.description ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _imageUrlController.dispose();
    _priceController.dispose();
    _bestTimeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final repository = ref.read(placeRepositoryProvider);
    final name = _nameController.text.trim();
    final location = _locationController.text.trim();
    final imageUrl = _imageUrlController.text.trim();
    final price = double.parse(_priceController.text.trim());
    final bestTime = _bestTimeController.text.trim();
    final description = _descriptionController.text.trim();

    try {
      String message;
      if (_isEditing) {
        // UPDATE (PUT)
        final updated = widget.place!.copyWith(
          name: name,
          location: location,
          imageUrl: imageUrl,
          ticketPrice: price,
          bestTime: bestTime,
          description: description,
        );
        final online = await repository.updatePlace(updated);
        message = online
            ? '$name updated'
            : 'Offline: changes saved on the phone and will sync later';
      } else {
        // CREATE (POST)
        final newPlace = Place(
          name: name,
          location: location,
          imageUrl: imageUrl,
          ticketPrice: price,
          bestTime: bestTime,
          description: description,
        );
        final online = await repository.addPlace(newPlace);
        message = online
            ? '$name added'
            : 'Offline: $name saved on the phone and will sync later';
      }
      if (!mounted) return;
      showMessage(context, message);
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      showMessage(context, error.toString());
    }
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return 'Please enter $label';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Place' : 'Add Place')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Live preview of the image link
            PlaceImage(
              url: _imageUrlController.text.trim(),
              height: 160,
              width: double.infinity,
              borderRadius: BorderRadius.circular(12),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Place name',
                prefixIcon: Icon(Icons.place),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final error = _required(value, 'the place name');
                if (error != null) return error;
                if (value!.trim().length < 3) {
                  return 'Name must have at least 3 letters';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Location (e.g. Matale District)',
                prefixIcon: Icon(Icons.map),
                border: OutlineInputBorder(),
              ),
              validator: (value) => _required(value, 'the location'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _imageUrlController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Image link (ImgBB direct link)',
                prefixIcon: Icon(Icons.image),
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}), // refresh the preview
              validator: (value) {
                final error = _required(value, 'an image link');
                if (error != null) return error;
                final link = value!.trim();
                if (!link.startsWith('http')) {
                  return 'The link must start with http';
                }
                // "https://ibb.co/abc" is the ImgBB web page, not the photo.
                if (link.contains('://ibb.co/')) {
                  return 'This is the ImgBB page link. Choose "Direct links" '
                      '(https://i.ibb.co/...jpg)';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Ticket price (Rs.) - type 0 if free',
                prefixIcon: Icon(Icons.confirmation_number),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final error = _required(value, 'the ticket price');
                if (error != null) return error;
                final price = double.tryParse(value!.trim());
                if (price == null) return 'Price must be a number';
                if (price < 0) return 'Price cannot be negative';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _bestTimeController,
              decoration: const InputDecoration(
                labelText: 'Best time to visit (e.g. December - April)',
                prefixIcon: Icon(Icons.wb_sunny),
                border: OutlineInputBorder(),
              ),
              validator: (value) => _required(value, 'the best time'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              maxLength: 400,
              decoration: const InputDecoration(
                labelText: 'Description (about 3 lines)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final error = _required(value, 'a description');
                if (error != null) return error;
                if (value!.trim().length < 20) {
                  return 'Please write at least 20 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_isEditing ? 'Save changes' : 'Add place'),
            ),
          ],
        ),
      ),
    );
  }
}
