import 'package:flutter/material.dart';
import 'package:nudge/gen/assets.gen.dart';

class EventImageWidget extends StatelessWidget {
  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;

  const EventImageWidget({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    // Check if it's a URL or local asset
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      // It's a network image
      return Image.network(
        imagePath,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: Colors.grey[200],
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          // Fallback to default image if network image fails
          return Image.asset(
            Assets.images.event1.path,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: width,
                height: height,
                color: Colors.grey[300],
                child: const Icon(
                  Icons.event,
                  color: Colors.grey,
                  size: 40,
                ),
              );
            },
          );
        },
      );
    } else {
      // It's a local asset
      return Image.asset(
        imagePath.isNotEmpty ? imagePath : Assets.images.event1.path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          print('Error loading asset: $imagePath, Error: $error');
          // Try different fallback images
          return Image.asset(
            Assets.images.event2.path,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (context, error2, stackTrace2) {
              print('Error loading fallback asset: ${Assets.images.event2.path}, Error: $error2');
              // Final fallback: colored container with icon
              return Container(
                width: width,
                height: height,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF7641C2).withOpacity(0.3),
                      const Color(0xFF7641C2).withOpacity(0.1),
                    ],
                  ),
                ),
                child: const Icon(
                  Icons.event,
                  color: Color(0xFF7641C2),
                  size: 40,
                ),
              );
            },
          );
        },
      );
    }
  }
}
