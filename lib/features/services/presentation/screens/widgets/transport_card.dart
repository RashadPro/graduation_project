import 'package:flutter/material.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/services/data/models/transport.dart';
import 'package:url_launcher/url_launcher.dart';

class TransportCard extends StatelessWidget {
  final Transport transport;
  final VoidCallback? onTap;

  const TransportCard({
    super.key,
    required this.transport,
    this.onTap,
  });

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    await launchUrl(launchUri);
  }

  IconData _getVehicleIcon(String vehicleType) {
    switch (vehicleType.toLowerCase()) {
      case 'ميكروباص':
        return Icons.airport_shuttle;
      case 'تاكسي':
        return Icons.local_taxi;
      case 'أتوبيس':
        return Icons.directions_bus;
      default:
        return Icons.directions_car;
    }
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
                    // Vehicle Icon
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF9500).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getVehicleIcon(transport.vehicleType),
                        color: const Color(0xFFFF9500),
                        size: 30,
                      ),
                    ),
                    
                    const SizedBox(width: 16),
                    
                    // Driver Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Driver Name
                          Text(
                            transport.driverName,
                            style: context.text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A1A1A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          
                          const SizedBox(height: 4),
                          
                          // Vehicle Type
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF9500).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              transport.vehicleType,
                              style: context.text.bodySmall?.copyWith(
                                color: const Color(0xFFFF9500),
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Availability Status
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: transport.isAvailable 
                            ? const Color(0xFF4CD964).withOpacity(0.1)
                            : const Color(0xFFFF3B30).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        transport.isAvailable ? 'متاح' : 'مشغول',
                        style: context.text.bodySmall?.copyWith(
                          color: transport.isAvailable 
                              ? const Color(0xFF4CD964)
                              : const Color(0xFFFF3B30),
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Route
                if (transport.route.isNotEmpty)
                  Row(
                    children: [
                      const Icon(
                        Icons.route,
                        size: 16,
                        color: Color(0xFF8F9AB0),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          transport.route,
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
                
                // Vehicle Type (instead of license plate)
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.directions_bus,
                      size: 16,
                      color: Color(0xFF8F9AB0),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'نوع المركبة: ${transport.vehicleType}',
                      style: context.text.bodySmall?.copyWith(
                        color: const Color(0xFF8F9AB0),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                
                // Capacity
                if (transport.capacity > 1) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.people,
                        size: 16,
                        color: Color(0xFF8F9AB0),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'السعة: ${transport.capacity} راكب',
                        style: context.text.bodySmall?.copyWith(
                          color: const Color(0xFF8F9AB0),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
                
                // Schedule
                if (transport.schedule.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'المواعيد:',
                    style: context.text.bodySmall?.copyWith(
                      color: const Color(0xFF1A1A1A),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: transport.schedule.split(',').take(3).map((time) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: const Color(0xFFFF9500).withOpacity(0.2),
                          ),
                        ),
                        child: Text(
                          time,
                          style: context.text.bodySmall?.copyWith(
                            color: const Color(0xFF8F9AB0),
                            fontSize: 10,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (transport.schedule.length > 3)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '+${transport.schedule.length - 3} موعد آخر',
                        style: context.text.bodySmall?.copyWith(
                          color: const Color(0xFFFF9500),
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
                    if (transport.rating > 0)
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Color(0xFFFFB800),
                            size: 14,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            transport.rating.toStringAsFixed(1),
                            style: context.text.bodySmall?.copyWith(
                              color: const Color(0xFF8F9AB0),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    
                    // Price (using regular price instead of pricePerKm)
                    const SizedBox(width: 12),
                    Text(
                      '${transport.price.toStringAsFixed(1)} ج.م',
                      style: context.text.bodySmall?.copyWith(
                        color: const Color(0xFF8F9AB0),
                        fontSize: 11,
                      ),
                    ),
                    
                    const Spacer(),
                    
                    // Call Button
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF9500),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _makePhoneCall(transport.phoneNumber),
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
