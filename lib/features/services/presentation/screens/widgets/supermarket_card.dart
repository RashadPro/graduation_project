import 'package:flutter/material.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/services/data/models/supermarket_model.dart';
import 'package:url_launcher/url_launcher.dart';

class SupermarketCard extends StatelessWidget {
  final Supermarket supermarket;
  final VoidCallback? onTap;

  const SupermarketCard({
    super.key,
    required this.supermarket,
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
                    // Supermarket Icon/Avatar
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C7B7F).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: supermarket.iconPath.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                supermarket.iconPath,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.shopping_cart,
                                    color: Color(0xFF6C7B7F),
                                    size: 30,
                                  );
                                },
                              ),
                            )
                          : const Icon(
                              Icons.shopping_cart,
                              color: Color(0xFF6C7B7F),
                              size: 30,
                            ),
                    ),
                    
                    const SizedBox(width: 16),
                    
                    // Supermarket Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name
                          Text(
                            supermarket.name,
                            style: context.text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A1A1A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          
                          const SizedBox(height: 4),
                          
                          // Features Row
                          Row(
                            children: [
                              if (supermarket.hasDelivery)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6C7B7F).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'توصيل',
                                    style: context.text.bodySmall?.copyWith(
                                      color: const Color(0xFF6C7B7F),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              
                              if (supermarket.hasOnlineOrdering) ...[
                                if (supermarket.hasDelivery) const SizedBox(width: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF007AFF).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'طلب أونلاين',
                                    style: context.text.bodySmall?.copyWith(
                                      color: const Color(0xFF007AFF),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    
                    // Availability Status
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: supermarket.isAvailable 
                            ? const Color(0xFF6C7B7F) 
                            : const Color(0xFFFF3B30),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Address
                if (supermarket.address.isNotEmpty)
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
                          supermarket.address,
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
                if (supermarket.openingHours.isNotEmpty) ...[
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
                        supermarket.openingHours,
                        style: context.text.bodySmall?.copyWith(
                          color: const Color(0xFF8F9AB0),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
                
                // Categories
                if (supermarket.categories.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: supermarket.categories.take(4).map((category) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: const Color(0xFF6C7B7F).withOpacity(0.2),
                          ),
                        ),
                        child: Text(
                          category,
                          style: context.text.bodySmall?.copyWith(
                            color: const Color(0xFF8F9AB0),
                            fontSize: 10,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (supermarket.categories.length > 4)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '+${supermarket.categories.length - 4} فئة أخرى',
                        style: context.text.bodySmall?.copyWith(
                          color: const Color(0xFF6C7B7F),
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
                    if (supermarket.rating > 0)
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Color(0xFFFFB800),
                            size: 14,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            supermarket.rating.toStringAsFixed(1),
                            style: context.text.bodySmall?.copyWith(
                              color: const Color(0xFF8F9AB0),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    
                    // Delivery Fee
                    if (supermarket.hasDelivery && supermarket.deliveryFee > 0) ...[
                      const SizedBox(width: 12),
                      Text(
                        'رسوم التوصيل: ${supermarket.deliveryFee.toStringAsFixed(0)} ج.م',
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
                        color: const Color(0xFF6C7B7F),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _makePhoneCall(supermarket.phoneNumber),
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
