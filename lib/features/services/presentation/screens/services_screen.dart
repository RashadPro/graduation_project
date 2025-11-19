import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/services/presentation/screens/widgets/service_category_card.dart';
import 'package:nudge/features/services/presentation/screens/water_companies_screen.dart';
import 'package:nudge/features/services/presentation/screens/industrials_screen.dart';
import 'package:nudge/features/services/presentation/screens/restaurants_screen.dart';
import 'package:nudge/features/services/presentation/screens/supermarkets_screen.dart';
import 'package:nudge/features/services/presentation/screens/transport_screen.dart';
import 'package:nudge/features/services/presentation/screens/healthcare_screen.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = [
      {
        'icon': Icons.water_drop,
        'title': 'Water',
        'color': const Color(0xFF4A90E2), // Blue like in image
      },
      {
        'icon': Icons.factory,
        'title': 'Industrials', 
        'color': const Color(0xFF8E8E93), // Grey like in image
      },
      {
        'icon': Icons.restaurant,
        'title': 'Restaurants',
        'color': const Color(0xFFFF6B35), // Orange-red like in image
      },
      {
        'icon': Icons.local_grocery_store,
        'title': 'Supermarkets',
        'color': const Color(0xFF4CAF50), // Better green color
      },
      {
        'icon': Icons.directions_bus,
        'title': 'Transport',
        'color': const Color(0xFFFF9500), // Orange like in image
      },
      {
        'icon': Icons.local_hospital,
        'title': 'Healthcare',
        'color': const Color(0xFF5AC8FA), // Light blue like in image
      },
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20),
          // Header
          Padding(
            padding: const EdgeInsets.only(
              left: 18.0,
              right: 18.0,
              bottom: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Service Categories',
                  style: context.text.labelLarge?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.boldTextColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose a service category to explore',
                  style: context.text.labelMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF8F9AB0),
                  ),
                ),
              ],
            ),
          ),
          
          // Services Grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1.0,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: services.length,
              itemBuilder: (context, index) {
                final service = services[index];
                return ServiceCategoryCard(
                  icon: service['icon'] as IconData,
                  title: service['title'] as String,
                  color: service['color'] as Color,
                  onTap: () {
                    // Navigate to service details
                    switch (service['title']) {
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
                        print('Tapped on ${service['title']}');
                    }
                  },
                );
              },
            ),
          ),
          
          const SizedBox(height: 140),
        ],
      ),
    );
  }
}
