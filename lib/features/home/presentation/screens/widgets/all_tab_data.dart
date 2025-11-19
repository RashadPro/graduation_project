import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/places/presentation/screens/widgets/property_card.dart';
import 'package:nudge/features/places/presentation/screens/widgets/nearby_property_card.dart';
import 'package:nudge/features/places/presentation/controllers/places_controller.dart';
import 'package:nudge/features/profile/presentation/controllers/profile_controller.dart';
import 'package:nudge/common/event_image_widget.dart';
import 'package:nudge/features/events/presentation/screens/event_details_screen.dart';
import 'package:nudge/features/services/presentation/screens/water_companies_screen.dart';
import 'package:nudge/features/services/presentation/screens/industrials_screen.dart';
import 'package:nudge/features/services/presentation/screens/restaurants_screen.dart';
import 'package:nudge/features/services/presentation/screens/supermarkets_screen.dart';
import 'package:nudge/features/services/presentation/screens/transport_screen.dart';
import 'package:nudge/features/services/presentation/screens/healthcare_screen.dart';

class AllTabData extends StatefulWidget {
  const AllTabData({super.key});

  @override
  State<AllTabData> createState() => _AllTabDataState();
}

class _AllTabDataState extends State<AllTabData> {
  int selectedCategoryIndex = 0;
  late PlacesController controller;
  late ProfileController profileController;

  @override
  void initState() {
    super.initState();
    controller = Get.find<PlacesController>();
    profileController = Get.find<ProfileController>();
    
    // Load events when the widget initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      profileController.loadEvents();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [

        // Services Section
        Padding(
          padding: const EdgeInsets.only(left: 18.0, right: 18.0, top: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'City Services',
                style: context.text.labelLarge?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.boldTextColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 120,
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 24),
          child: ListView.builder(
            padding: const EdgeInsets.only(left: 18),
            shrinkWrap: true,
            scrollDirection: Axis.horizontal,
            itemCount: 6,
            itemBuilder: (context, index) {
              final services = [
                {'icon': Icons.water_drop, 'title': 'Water', 'color': const Color(0xFF4A90E2)},
                {'icon': Icons.factory, 'title': 'Industrials', 'color': const Color(0xFF8E8E93)},
                {'icon': Icons.restaurant, 'title': 'Restaurants', 'color': const Color(0xFFFF6B35)},
                {'icon': Icons.local_grocery_store, 'title': 'Supermarkets', 'color': const Color(0xFF2E7D32)},
                {'icon': Icons.directions_bus, 'title': 'Transport', 'color': const Color(0xFFFF9500)},
                {'icon': Icons.local_hospital, 'title': 'Healthcare', 'color': const Color(0xFF5AC8FA)},
              ];
              final service = services[index];
              return _buildServiceCard(
                context,
                icon: service['icon'] as IconData,
                title: service['title'] as String,
                color: service['color'] as Color,
              );
            },
          ),
        ),



        // Category Icons
        // Container(
        //   height: 100,
        //   margin: const EdgeInsets.only(bottom: 20, top: 8),
        //   child: ListView.separated(
        //     padding: const EdgeInsets.symmetric(horizontal: 18),
        //     scrollDirection: Axis.horizontal,
        //     itemCount: categories.length,
        //     separatorBuilder: (context, index) => const SizedBox(width: 16),
        //     itemBuilder: (context, index) {
        //       return CategoryIconButton(
        //         icon: categories[index]['icon'],
        //         label: categories[index]['name'],
        //         isSelected: selectedCategoryIndex == index,
        //         onTap: () {
        //           setState(() => selectedCategoryIndex = index);
        //           controller.filterByCategory(categories[index]['name']);
        //         },
        //       );
        //     },
        //   ),
        // ),

        // Recommended Section
        Padding(
          padding: const EdgeInsets.only(left: 18.0, right: 18.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Available Apartments',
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
        // Padding(
        //   padding: const EdgeInsets.only(left: 18.0, right: 18.0),
        //   child: Row(
        //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //     children: [
        //       Text(
        //         'Nearby your location',
        //         style: context.text.labelLarge?.copyWith(
        //           fontSize: 18,
        //           fontWeight: FontWeight.w600,
        //           color: AppColors.boldTextColor,
        //         ),
        //       ),
        //       GestureDetector(
        //         onTap: () {},
        //         child: Text(
        //           'More',
        //           style: context.text.labelMedium?.copyWith(
        //             fontSize: 14,
        //             fontWeight: FontWeight.w500,
        //             color: const Color(0xFF8F9AB0),
        //           ),
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
        // const SizedBox(height: 16),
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


        // Recommended For You Section (Events)
        Padding(
          padding: const EdgeInsets.only(left: 18.0, right: 18.0, top: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Latest Events',
                style: context.text.labelLarge?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.boldTextColor,
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Text(
                  'View All',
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
          final events = profileController.events;
          
          if (events.isEmpty) {
            return Container(
              height: 140,
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.event_note,
                    size: 40,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No events available',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }
          
          return Container(
            height: 140,
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 24),
            child: ListView.builder(
              padding: const EdgeInsets.only(left: 18),
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                return _buildEventCard(context, event: event);
              },
            ),
          );
        }),

        SizedBox(height: 140),
      ],
    );
  
  
  }

  Widget _buildEventCard(BuildContext context, {required dynamic event}) {
    return GestureDetector(
      onTap: () => Get.to(() => EventDetailsScreen(event: event)),
      child: Container(
        width: 300,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Event Image
            Container(
              width: 100,
              height: 140,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                color: AppColors.purpleButton.withOpacity(0.1),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                child: EventImageWidget(
                  imagePath: event.imagePath,
                  fit: BoxFit.cover,
                  width: 100,
                  height: 140,
                ),
              ),
            ),
            // Event Details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Date and Time
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 12,
                          color: AppColors.purpleButton,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${event.date} • ${event.time}',
                          style: context.text.bodySmall?.copyWith(
                            color: AppColors.purpleButton,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Event Title
                    Text(
                      event.title,
                      style: context.text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.boldTextColor,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Location
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 12,
                          color: const Color(0xFF8F9AB0),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.location,
                            style: context.text.bodySmall?.copyWith(
                              color: const Color(0xFF8F9AB0),
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
  }) {
    return GestureDetector(
      onTap: () {
        // Navigate to specific service screen
        switch (title) {
          case 'Water':
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const WaterCompaniesScreen(),
              ),
            );
            break;
          case 'Industrials':
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const IndustrialsScreen(),
              ),
            );
            break;
          case 'Restaurants':
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const RestaurantsScreen(),
              ),
            );
            break;
          case 'Supermarkets':
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SupermarketsScreen(),
              ),
            );
            break;
          case 'Transport':
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const TransportScreen(),
              ),
            );
            break;
          case 'Healthcare':
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const HealthcareScreen(),
              ),
            );
            break;
          default:
            print('Tapped on $title service');
        }
      },
      child: Container(
        width: 90,
        margin: EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.08),
              color.withOpacity(0.03),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withOpacity(0.15),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              offset: const Offset(0, 4),
              blurRadius: 12,
              spreadRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              offset: const Offset(0, 2),
              blurRadius: 6,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon Container
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withOpacity(0.2),
                    color.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: color.withOpacity(0.2),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.15),
                    offset: const Offset(0, 2),
                    blurRadius: 4,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Icon(
                icon,
                size: 26,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            // Title
            Text(
              title,
              style: context.text.bodySmall?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1A202C),
                letterSpacing: 0.2,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
