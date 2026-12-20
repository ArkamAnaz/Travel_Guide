import 'package:material_ui/material_ui.dart';

/// CUSTOM COMPONENT: shows an online image (ImgBB link).
/// If the link is empty, broken, or there is no internet, it shows an icon.
class PlaceImage extends StatelessWidget {
  final String url;
  final double height;
  final double? width;
  final BorderRadius borderRadius;

  const PlaceImage({
    super.key,
    required this.url,
    this.height = 180,
    this.width,
    this.borderRadius = BorderRadius.zero,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: url.isEmpty
          ? _placeholder(context)
          : Image.network(
              url,
              height: height,
              width: width,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => _placeholder(context),
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return SizedBox(
                  height: height,
                  width: width,
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              },
            ),
    );
  }

  Widget _placeholder(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: height,
      width: width,
      color: colors.primaryContainer,
      child: Icon(Icons.landscape, size: 40, color: colors.onPrimaryContainer),
    );
  }
}
