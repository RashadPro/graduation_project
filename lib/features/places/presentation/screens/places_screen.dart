import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/places/presentation/screens/widgets/property_card.dart';
import 'package:nudge/features/places/presentation/screens/widgets/nearby_property_card.dart';
import 'package:nudge/features/places/presentation/screens/widgets/category_icon_button.dart';
import 'package:nudge/features/places/presentation/controllers/places_controller.dart';

class PlacesScreen extends StatefulWidget {
  const PlacesScreen({super.key});

  @override
  State<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends State<PlacesScreen> {
  int selectedCategoryIndex = 0;
  final controller = Get.find<PlacesController>();

  final List<Map<String, dynamic>> categories = [
    {'name': 'All', 'icon': Icons.apps},
    {'name': 'Apartment', 'icon': Icons.apartment},
    {'name': 'Condo', 'icon': Icons.business},
    {'name': 'House', 'icon': Icons.home},
    {'name': 'Villa', 'icon': Icons.villa},
    {'name': 'Studio', 'icon': Icons.domain},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 20),
        // Category Icons
        Container(
          height: 100,
          margin: const EdgeInsets.only(bottom: 20, top: 8),
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              return CategoryIconButton(
                icon: categories[index]['icon'],
                label: categories[index]['name'],
                isSelected: selectedCategoryIndex == index,
                onTap: () {
                  setState(() => selectedCategoryIndex = index);
                  controller.filterByCategory(categories[index]['name']);
                },
              );
            },
          ),
        ),

        // Recommended Section
        Padding(
          padding: const EdgeInsets.only(left: 18.0, right: 18.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recommended',
                style: context.text.labelLarge?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.boldTextColor,
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Text(
                  'More',
                  style: context.text.labelMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF8F9AB0),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Obx(() {
          if (controller.isLoading.value) {
            return Container(
              height: 320,
              alignment: Alignment.center,
              child: CircularProgressIndicator(
                color: AppColors.purpleButton,
              ),
            );
          }

          if (controller.recommendedHousing.isEmpty) {
            return Container(
              height: 320,
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.home_outlined,
                    size: 60,
                    color: AppColors.neutral300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No properties available',
                    style: context.text.titleMedium?.copyWith(
                      color: AppColors.neutral500,
                    ),
                  ),
                ],
              ),
            );
          }

          return Container(
            height: 320,
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 24),
            child: ListView.builder(
              padding: const EdgeInsets.only(left: 18),
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              itemCount: controller.recommendedHousing.length,
              itemBuilder: (context, index) {
                final housing = controller.recommendedHousing[index];
                return PropertyCard(
                  image: housing.mainImage ?? 'assets/images/map.png',
                  title: housing.title,
                  location: housing.location,
                  price: '\$${housing.price.toStringAsFixed(0)}/month',
                  beds: housing.bedrooms ?? 0,
                  baths: housing.bathrooms ?? 0,
                  sqft: housing.area?.toInt() ?? 0,
                  rating: 4.5,
                  description: housing.description,
                  galleryImages: housing.images,
                );
              },
            ),
          );
        }),

        // Nearby your location Section
        Padding(
          padding: const EdgeInsets.only(left: 18.0, right: 18.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Nearby your location',
                style: context.text.labelLarge?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.boldTextColor,
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Text(
                  'More',
                  style: context.text.labelMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF8F9AB0),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Obx(() {
          if (controller.nearbyHousing.isEmpty) {
            return const SizedBox.shrink();
          }

          return Container(
            height: 130,
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 20),
            child: ListView.builder(
              padding: const EdgeInsets.only(left: 18),
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              itemCount: controller.nearbyHousing.length,
              itemBuilder: (context, index) {
                final housing = controller.nearbyHousing[index];
                return NearbyPropertyCard(
                  image: housing.mainImage ?? 'assets/images/map.png',
                  title: housing.title,
                  location: housing.location,
                  price: '\$${housing.price.toStringAsFixed(0)}',
                  beds: housing.bedrooms ?? 0,
                  baths: housing.bathrooms ?? 0,
                  sqft: housing.area?.toInt() ?? 0,
                  rating: 4.5,
                  description: housing.description,
                  galleryImages: housing.images,
                );
              },
            ),
          );
        }),
        const SizedBox(height: 140),
      ],
    );
  }
}
