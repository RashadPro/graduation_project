import 'package:flutter/material.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/services/data/models/restaurant_model.dart';
import 'package:url_launcher/url_launcher.dart';

class RestaurantCard extends StatelessWidget {
  final Restaurant restaurant;
  final VoidCallback? onTap;

  const RestaurantCard({
    super.key,
    required this.restaurant,
    this.onTap,
  });

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    await launchUrl(launchUri);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    // Restaurant Icon/Avatar
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B35).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: restaurant.iconPath.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                restaurant.iconPath,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.restaurant,
                                    color: Color(0xFFFF6B35),
                                    size: 30,
                                  );
                                },
                              ),
                            )
                          : const Icon(
                              Icons.restaurant,
                              color: Color(0xFFFF6B35),
                              size: 30,
                            ),
                    ),
                    
                    const SizedBox(width: 16),
                    
                    // Restaurant Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name
                          Text(
                            restaurant.name,
                            style: context.text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A1A1A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          
                          const SizedBox(height: 4),
                          
                          // Cuisine Type
                          if (restaurant.cuisine.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF6B35).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                restaurant.cuisine,
                                style: context.text.bodySmall?.copyWith(
                                  color: const Color(0xFFFF6B35),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    
                    // Delivery Badge
                    if (restaurant.hasDelivery)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CD964).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.delivery_dining,
                              size: 12,
                              color: Color(0xFF4CD964),
                            ),
                            const SizedBox(width: 2),
                            Text(
                              'توصيل',
                              style: context.text.bodySmall?.copyWith(
                                color: const Color(0xFF4CD964),
                                fontWeight: FontWeight.w600,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Address
                if (restaurant.address.isNotEmpty)
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 16,
                        color: Color(0xFF8F9AB0),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          restaurant.address,
                          style: context.text.bodySmall?.copyWith(
                            color: const Color(0xFF8F9AB0),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                
                // Opening Hours
                if (restaurant.openingHours.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 16,
                        color: Color(0xFF8F9AB0),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        restaurant.openingHours,
                        style: context.text.bodySmall?.copyWith(
                          color: const Color(0xFF8F9AB0),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
                
                // Specialties
                if (restaurant.specialties.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: restaurant.specialties.take(3).map((specialty) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: const Color(0xFFFF6B35).withOpacity(0.2),
                          ),
                        ),
                        child: Text(
                          specialty,
                          style: context.text.bodySmall?.copyWith(
                            color: const Color(0xFF8F9AB0),
                            fontSize: 10,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (restaurant.specialties.length > 3)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '+${restaurant.specialties.length - 3} طبق آخر',
                        style: context.text.bodySmall?.copyWith(
                          color: const Color(0xFFFF6B35),
                          fontSize: 10,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],
                
                const SizedBox(height: 12),
                
                // Bottom Row
                Row(
                  children: [
                    // Rating
                    if (restaurant.rating > 0)
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Color(0xFFFFB800),
                            size: 14,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            restaurant.rating.toStringAsFixed(1),
                            style: context.text.bodySmall?.copyWith(
                              color: const Color(0xFF8F9AB0),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    
                    // Delivery Fee
                    if (restaurant.hasDelivery && restaurant.deliveryFee > 0) ...[
                      const SizedBox(width: 12),
                      Text(
                        'رسوم التوصيل: ${restaurant.deliveryFee.toStringAsFixed(0)} ج.م',
                        style: context.text.bodySmall?.copyWith(
                          color: const Color(0xFF8F9AB0),
                          fontSize: 11,
                        ),
                      ),
                    ],
                    
                    const Spacer(),
                    
                    // Call Button
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B35),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _makePhoneCall(restaurant.phoneNumber),
                          borderRadius: BorderRadius.circular(12),
                          child: const Icon(
                            Icons.phone,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
