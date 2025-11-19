import 'package:cached_network_image/cached_network_image.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/places/presentation/screens/property_details_screen.dart';

class PropertyCard extends StatelessWidget {
  const PropertyCard({
    super.key,
    required this.image,
    required this.title,
    required this.location,
    required this.price,
    required this.beds,
    required this.baths,
    required this.sqft,
    required this.rating,
    this.description,
    this.galleryImages,
  });

  final String image;
  final String title;
  final String location;
  final String price;
  final int beds;
  final int baths;
  final int sqft;
  final double rating;
  final String? description;
  final List<String>? galleryImages;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.to(
          () => PropertyDetailsScreen(
            title: title,
            location: location,
            price: price,
            beds: beds,
            baths: baths,
            sqft: sqft,
            rating: rating,
            image: image,
            description: description ??
                '1691 Old Bayshore Hwy West is a well hand managed boutique building with only 32 suites that features a significantly Reduced Covid-19 Risk compared to the ...',
            galleryImages: galleryImages,
          ),
        );
      },
      child: Container(
      width: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF505588).withValues(alpha: 0.08),
            offset: const Offset(0, 4),
            blurRadius: 16,
          ),
        ],
      ),
      margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image with rating badge
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                child: image.startsWith('http')
                    ? CachedNetworkImage(
                        imageUrl: image,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColors.neutral50,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.purpleButton,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppColors.neutral50,
                          child: Icon(
                            Icons.home,
                            size: 60,
                            color: AppColors.neutral300,
                          ),
                        ),
                      )
                    : Image.asset(
                        image,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: AppColors.neutral50,
                          child: Icon(
                            Icons.home,
                            size: 60,
                            color: AppColors.neutral300,
                          ),
                        ),
                      ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star,
                        color: Color(0xFFFFC107),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        rating.toStringAsFixed(1),
                        style: context.text.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: AppColors.boldTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Property details
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title and price
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: context.text.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: AppColors.boldTextColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      price,
                      style: context.text.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: const Color(0xFFFF6B6B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Location
                Row(
                  children: [
                    Assets.images.mapPin.svg(
                      width: 13,
                      height: 13,
                      colorFilter: const ColorFilter.mode(
                        Color(0xFF8F9AB0),
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location,
                        style: context.text.labelMedium?.copyWith(
                          fontSize: 12,
                          color: const Color(0xFF8F9AB0),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Property features
                Row(
                  children: [
                    _buildFeature(
                      context,
                      Icons.bed_outlined,
                      '$beds Beds',
                    ),
                    const SizedBox(width: 12),
                    _buildFeature(
                      context,
                      Icons.bathtub_outlined,
                      '$baths Baths',
                    ),
                    const SizedBox(width: 12),
                    _buildFeature(
                      context,
                      Icons.square_foot_outlined,
                      '$sqft sqft',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildFeature(BuildContext context, IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: const Color(0xFF8F9AB0),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: context.text.labelMedium?.copyWith(
            fontSize: 12,
            color: const Color(0xFF8F9AB0),
          ),
        ),
      ],
    );
  }
}
