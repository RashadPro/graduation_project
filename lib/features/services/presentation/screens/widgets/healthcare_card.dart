import 'package:flutter/material.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/services/data/models/healthcare.dart';
import 'package:url_launcher/url_launcher.dart';

class HealthcareCard extends StatelessWidget {
  final Healthcare healthcare;
  final VoidCallback? onTap;

  const HealthcareCard({
    super.key,
    required this.healthcare,
    this.onTap,
  });

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    await launchUrl(launchUri);
  }

  IconData _getHealthcareIcon(String type) {
    switch (type.toLowerCase()) {
      case 'صيدلية':
        return Icons.local_pharmacy;
      case 'مستشفى':
        return Icons.local_hospital;
      case 'معمل':
        return Icons.biotech;
      default:
        return Icons.medical_services;
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'صيدلية':
        return const Color(0xFF4CD964);
      case 'مستشفى':
        return const Color(0xFFFF3B30);
      case 'معمل':
        return const Color(0xFF007AFF);
      default:
        return const Color(0xFF5AC8FA);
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
                    // Healthcare Icon
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: _getTypeColor(healthcare.type).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getHealthcareIcon(healthcare.type),
                        color: _getTypeColor(healthcare.type),
                        size: 30,
                      ),
                    ),
                    
                    const SizedBox(width: 16),
                    
                    // Healthcare Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name
                          Text(
                            healthcare.name,
                            style: context.text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A1A1A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          
                          const SizedBox(height: 4),
                          
                          // Type
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getTypeColor(healthcare.type).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              healthcare.type,
                              style: context.text.bodySmall?.copyWith(
                                color: _getTypeColor(healthcare.type),
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Features Column - using available properties
                    Column(
                      children: [
                        if (healthcare.isAvailable)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4CD964).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'متاح',
                              style: context.text.bodySmall?.copyWith(
                                color: const Color(0xFF4CD964),
                                fontWeight: FontWeight.w600,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        
                        if (healthcare.specialties.isNotEmpty) ...[
                          if (healthcare.isAvailable) const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF5AC8FA).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              healthcare.specialties.first,
                              style: context.text.bodySmall?.copyWith(
                                color: const Color(0xFF5AC8FA),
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
                
                const SizedBox(height: 12),
                
                // Address
                if (healthcare.address.isNotEmpty)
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
                          healthcare.address,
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
                
                // Working Hours (using available property)
                if (healthcare.workingHours.isNotEmpty) ...[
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
                        healthcare.workingHours,
                        style: context.text.bodySmall?.copyWith(
                          color: const Color(0xFF8F9AB0),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
                
                // Description (if available)
                if (healthcare.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 16,
                        color: Color(0xFF8F9AB0),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          healthcare.description,
                          style: context.text.bodySmall?.copyWith(
                            color: const Color(0xFF8F9AB0),
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                
                // Specialties
                if (healthcare.specialties.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: healthcare.specialties.take(3).map((specialty) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: _getTypeColor(healthcare.type).withOpacity(0.2),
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
                  if (healthcare.specialties.length > 3)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '+${healthcare.specialties.length - 3} تخصص آخر',
                        style: context.text.bodySmall?.copyWith(
                          color: _getTypeColor(healthcare.type),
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
                    if (healthcare.rating > 0)
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Color(0xFFFFB800),
                            size: 14,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            healthcare.rating.toStringAsFixed(1),
                            style: context.text.bodySmall?.copyWith(
                              color: const Color(0xFF8F9AB0),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    
                    // Availability Status
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: healthcare.isAvailable 
                            ? const Color(0xFF4CD964).withOpacity(0.1)
                            : const Color(0xFFFF3B30).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        healthcare.isAvailable ? 'مفتوح' : 'مغلق',
                        style: context.text.bodySmall?.copyWith(
                          color: healthcare.isAvailable 
                              ? const Color(0xFF4CD964)
                              : const Color(0xFFFF3B30),
                          fontWeight: FontWeight.w600,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    
                    const Spacer(),
                    
                    // Call Button
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _getTypeColor(healthcare.type),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _makePhoneCall(healthcare.phoneNumber),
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
