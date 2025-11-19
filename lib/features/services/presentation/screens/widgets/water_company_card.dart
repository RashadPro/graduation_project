import 'package:flutter/material.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/services/data/models/water_company_model.dart';
import 'package:url_launcher/url_launcher.dart';

class WaterCompanyCard extends StatelessWidget {
  final WaterCompany company;
  final VoidCallback? onTap;

  const WaterCompanyCard({
    super.key,
    required this.company,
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
            child: Row(
              children: [
                // Company Icon/Logo
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4A90E2).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: company.iconPath.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            company.iconPath,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.water_drop,
                                color: Color(0xFF4A90E2),
                                size: 30,
                              );
                            },
                          ),
                        )
                      : const Icon(
                          Icons.water_drop,
                          color: Color(0xFF4A90E2),
                          size: 30,
                        ),
                ),
                
                const SizedBox(width: 16),
                
                // Company Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Company Name
                      Text(
                        company.name,
                        style: context.text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1A1A1A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      const SizedBox(height: 4),
                      
                      // Address
                      if (company.address.isNotEmpty)
                        Text(
                          company.address,
                          style: context.text.bodySmall?.copyWith(
                            color: const Color(0xFF8F9AB0),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      
                      const SizedBox(height: 8),
                      
                      // Price and Rating Row
                      Row(
                        children: [
                          // Price
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4A90E2).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${company.pricePerGallon.toStringAsFixed(0)} ج.م',
                              style: context.text.bodySmall?.copyWith(
                                color: const Color(0xFF4A90E2),
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          
                          const SizedBox(width: 8),
                          
                          // Rating
                          if (company.rating > 0)
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Color(0xFFFFB800),
                                  size: 14,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  company.rating.toStringAsFixed(1),
                                  style: context.text.bodySmall?.copyWith(
                                    color: const Color(0xFF8F9AB0),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          
                          const Spacer(),
                          
                          // Availability Status
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: company.isAvailable 
                                  ? const Color(0xFF4CD964) 
                                  : const Color(0xFFFF3B30),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // Call Button
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4A90E2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _makePhoneCall(company.phoneNumber),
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
          ),
        ),
      ),
    );
  }
}
