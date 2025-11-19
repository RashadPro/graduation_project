import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nudge/core/extension/extensions.dart';

class PropertyDetailsScreen extends StatefulWidget {
  const PropertyDetailsScreen({
    super.key,
    required this.title,
    required this.location,
    required this.price,
    required this.beds,
    required this.baths,
    required this.sqft,
    required this.rating,
    required this.image,
    required this.description,
    this.galleryImages,
  });

  final String title;
  final String location;
  final String price;
  final int beds;
  final int baths;
  final int sqft;
  final double rating;
  final String image;
  final String description;
  final List<String>? galleryImages;

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  bool isBookmarked = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final galleryImages = widget.galleryImages ??
        [
          'assets/images/map.png',
          'assets/images/park.png',
          'assets/images/event1.png',
          'assets/images/event2.png',
        ];

    return CustomScaffold(
      child: AppScaffold(
        backgroundColor: AppColors.neutral25,
        body: Column(
          children: [
            // Header with image
            Stack(
              children: [
                // Main image
                SizedBox(
                  height: 300,
                  width: double.infinity,
                  child: widget.image.startsWith('http')
                      ? CachedNetworkImage(
                          imageUrl: widget.image,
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
                              size: 80,
                              color: AppColors.neutral300,
                            ),
                          ),
                        )
                      : Image.asset(
                          widget.image,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: AppColors.neutral50,
                            child: Icon(
                              Icons.home,
                              size: 80,
                              color: AppColors.neutral300,
                            ),
                          ),
                        ),
                ),
                // Back button
                Positioned(
                  top: 50,
                  left: 18,
                  child: GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.boldTextColor,
                        size: 18,
                      ),
                    ),
                  ),
                ),
                // Bookmark button
                Positioned(
                  top: 50,
                  right: 18,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        isBookmarked = !isBookmarked;
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        isBookmarked ? Icons.favorite : Icons.favorite_border,
                        color: const Color(0xFFFF6B6B),
                        size: 20,
                      ),
                    ),
                  ),
                ),
                // Rating badge
                Positioned(
                  top: 50,
                  right: 70,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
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
                          widget.rating.toStringAsFixed(1),
                          style: context.text.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: AppColors.boldTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Title overlay
                Positioned(
                  top: 30,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      'Details',
                      style: context.text.labelLarge?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.boldTextColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title and price
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              widget.title,
                              style: context.text.labelLarge?.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppColors.boldTextColor,
                              ),
                            ),
                          ),
                          Text(
                            widget.price,
                            style: context.text.labelLarge?.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFFF6B6B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Location
                      Row(
                        children: [
                          Assets.images.mapPin.svg(
                            width: 16,
                            height: 16,
                            colorFilter: const ColorFilter.mode(
                              Color(0xFF8F9AB0),
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              widget.location,
                              style: context.text.labelMedium?.copyWith(
                                fontSize: 14,
                                color: const Color(0xFF8F9AB0),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Features
                      Row(
                        children: [
                          _buildFeature(
                            context,
                            Icons.bed_outlined,
                            '${widget.beds} Beds',
                          ),
                          const SizedBox(width: 20),
                          _buildFeature(
                            context,
                            Icons.bathtub_outlined,
                            '${widget.baths} Baths',
                          ),
                          const SizedBox(width: 20),
                          _buildFeature(
                            context,
                            Icons.square_foot_outlined,
                            '${widget.sqft} sqft',
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Description
                      Text(
                        'Description',
                        style: context.text.labelLarge?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.boldTextColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.description,
                        style: context.text.labelMedium?.copyWith(
                          fontSize: 14,
                          color: const Color(0xFF8F9AB0),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () {
                          // Show full description
                        },
                        child: Text(
                          'Read More',
                          style: context.text.labelMedium?.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFFF6B6B),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Gallery
                      Text(
                        'Gallery',
                        style: context.text.labelLarge?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.boldTextColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 90,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: galleryImages.length,
                          itemBuilder: (context, index) {
                            final isLast = index == galleryImages.length - 1;
                            return Container(
                              margin: const EdgeInsets.only(right: 12),
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: galleryImages[index].startsWith('http')
                                        ? CachedNetworkImage(
                                            imageUrl: galleryImages[index],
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
                                                Icons.image,
                                                size: 30,
                                                color: AppColors.neutral300,
                                              ),
                                            ),
                                          )
                                        : Image.asset(
                                            galleryImages[index],
                                            width: 90,
                                            height: 90,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) => Container(
                                              width: 90,
                                              height: 90,
                                              color: AppColors.neutral50,
                                              child: Icon(
                                                Icons.image,
                                                size: 30,
                                                color: AppColors.neutral300,
                                              ),
                                            ),
                                          ),
                                  ),
                                  if (isLast && galleryImages.length > 4)
                                    Positioned.fill(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Container(
                                          color: Colors.black.withValues(
                                            alpha: 0.5,
                                          ),
                                          child: Center(
                                            child: Text(
                                              '+${galleryImages.length - 3}',
                                              style: context.text.labelLarge
                                                  ?.copyWith(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.white,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        // Rent Now button
        bottomNavigationBar: Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: context.devicePaddingBottom + 16,
            top: 16,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: AppOutlinedButton(
            onPressed: () {
              // Handle rent now action
            },
            text: 'Rent Now',
            backgroundColor: const Color(0xFFFF6B6B),
            borderColor: const Color(0xFFFF6B6B),
            height: 56,
            width: double.infinity,
            textStyle: context.text.labelLarge?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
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
          size: 18,
          color: const Color(0xFF8F9AB0),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: context.text.labelMedium?.copyWith(
            fontSize: 13,
            color: const Color(0xFF8F9AB0),
          ),
        ),
      ],
    );
  }
}
