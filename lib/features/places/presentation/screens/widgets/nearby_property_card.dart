import 'package:cached_network_image/cached_network_image.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/places/presentation/screens/property_details_screen.dart';

class NearbyPropertyCard extends StatelessWidget {
  const NearbyPropertyCard({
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
        borderRadius: BorderRadius.circular(16),
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF505588).withValues(alpha: 0.06),
            offset: const Offset(0, 2),
            blurRadius: 12,
          ),
        ],
      ),
      margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: image.startsWith('http')
                  ? CachedNetworkImage(
                      imageUrl: image,
                      width: 90,
                      height: 90,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        width: 90,
                        height: 90,
                        color: AppColors.neutral50,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.purpleButton,
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        width: 90,
                        height: 90,
                        color: AppColors.neutral50,
                        child: Icon(
                          Icons.home,
                          size: 30,
                          color: AppColors.neutral300,
                        ),
                      ),
                    )
                  : Image.asset(
                      image,
                      width: 90,
                      height: 90,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 90,
                        height: 90,
                        color: AppColors.neutral50,
                        child: Icon(
                          Icons.home,
                          size: 30,
                          color: AppColors.neutral300,
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            // Property details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Title
                  Text(
                    title,
                    style: context.text.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.boldTextColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Location
                  Row(
                    children: [
                      Assets.images.mapPin.svg(
                        width: 12,
                        height: 12,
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
                            fontSize: 11,
                            color: const Color(0xFF8F9AB0),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Features
                  Row(
                    children: [
                      _buildFeature(context, Icons.bed_outlined, beds.toString()),
                      const SizedBox(width: 8),
                      _buildFeature(context, Icons.bathtub_outlined, baths.toString()),
                      const SizedBox(width: 8),
                      _buildFeature(context, Icons.square_foot_outlined, sqft.toString()),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Price and rating
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        price,
                        style: context.text.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: const Color(0xFFFF6B6B),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Color(0xFFFFC107),
                            size: 14,
                          ),
                          const SizedBox(width: 2),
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
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildFeature(BuildContext context, IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14,
          color: const Color(0xFF8F9AB0),
        ),
        const SizedBox(width: 2),
        Text(
          text,
          style: context.text.labelMedium?.copyWith(
            fontSize: 11,
            color: const Color(0xFF8F9AB0),
          ),
        ),
      ],
    );
  }
}
