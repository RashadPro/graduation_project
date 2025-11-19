import 'package:flutter/material.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/services/data/models/industrial_model.dart';
import 'package:url_launcher/url_launcher.dart';

class IndustrialCard extends StatelessWidget {
  final Industrial industrial;
  final VoidCallback? onTap;

  const IndustrialCard({
    super.key,
    required this.industrial,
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
                    // Industrial Icon/Avatar
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: const Color(0xFF8E8E93).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: industrial.iconPath.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                industrial.iconPath,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.build,
                                    color: Color(0xFF8E8E93),
                                    size: 30,
                                  );
                                },
                              ),
                            )
                          : const Icon(
                              Icons.build,
                              color: Color(0xFF8E8E93),
                              size: 30,
                            ),
                    ),
                    
                    const SizedBox(width: 16),
                    
                    // Industrial Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name
                          Text(
                            industrial.name,
                            style: context.text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A1A1A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          
                          const SizedBox(height: 4),
                          
                          // Profession
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF8E8E93).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              industrial.profession,
                              style: context.text.bodySmall?.copyWith(
                                color: const Color(0xFF8E8E93),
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
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: industrial.isAvailable 
                            ? const Color(0xFF4CD964) 
                            : const Color(0xFFFF3B30),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Address
                if (industrial.address.isNotEmpty)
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
                          industrial.address,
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
                
                // Services
                if (industrial.services.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: industrial.services.take(3).map((service) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: const Color(0xFF8E8E93).withOpacity(0.2),
                          ),
                        ),
                        child: Text(
                          service,
                          style: context.text.bodySmall?.copyWith(
                            color: const Color(0xFF8F9AB0),
                            fontSize: 10,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (industrial.services.length > 3)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '+${industrial.services.length - 3} خدمة أخرى',
                        style: context.text.bodySmall?.copyWith(
                          color: const Color(0xFF8E8E93),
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
                    if (industrial.rating > 0)
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Color(0xFFFFB800),
                            size: 14,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            industrial.rating.toStringAsFixed(1),
                            style: context.text.bodySmall?.copyWith(
                              color: const Color(0xFF8F9AB0),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    
                    const Spacer(),
                    
                    // Call Button
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFF8E8E93),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _makePhoneCall(industrial.phoneNumber),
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
