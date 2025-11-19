import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/home/presentation/controllers/home_controller.dart';
import 'package:nudge/features/connect_request/data/services/supabase_connection_service.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({
    super.key,
    required this.userId,
    required this.name,
    required this.email,
    this.profileImage,
    this.bio,
  });

  final String userId;
  final String name;
  final String email;
  final String? profileImage;
  final String? bio;

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _connectionService = SupabaseConnectionService();
  String? _connectionStatus;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkConnectionStatus();
  }

  Future<void> _checkConnectionStatus() async {
    try {
      final status = await _connectionService.getConnectionStatus(widget.userId);
      if (mounted) {
        setState(() {
          _connectionStatus = status;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _removeConnection() async {
    try {
      await _connectionService.removeConnection(widget.userId);
      if (mounted) {
        setState(() {
          _connectionStatus = null;
        });
        Get.snackbar(
          'Success',
          'Connection removed successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to remove connection: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();

    return CustomScaffold(
      child: AppScaffold(
        appBar: CustomAppBar(
          title: 'Profile',
          centerTitle: false,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.only(top: context.devicePaddingTop + 20),
          child: Column(
            children: [
              // Profile Image with Border
              Center(
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.purpleButton,
                        AppColors.purpleButton.withOpacity(0.6),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.purpleButton.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.white,
                    ),
                    padding: const EdgeInsets.all(4),
                    child: ClipOval(
                      child: widget.profileImage != null && widget.profileImage!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: widget.profileImage!,
                              fit: BoxFit.cover,
                              width: 120,
                              height: 120,
                              placeholder: (context, url) => Container(
                                color: AppColors.neutral100,
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: AppColors.neutral100,
                                child: const Icon(
                                  Icons.person,
                                  size: 60,
                                  color: AppColors.neutral500,
                                ),
                              ),
                            )
                          : Container(
                              color: AppColors.neutral100,
                              child: const Icon(
                                Icons.person,
                                size: 60,
                                color: AppColors.neutral500,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Name
              Text(
                widget.name.isEmpty ? 'User' : widget.name,
                style: context.text.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.boldTextColor,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 8),

              // Location (placeholder)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: AppColors.neutral500,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Gold Coast, AUS',
                    style: context.text.bodyMedium?.copyWith(
                      color: AppColors.neutral500,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // Action Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _buildActionButtons(context, homeController),
              ),
              const SizedBox(height: 30),

              // Status Section
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFEEEEEE),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status',
                      style: context.text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.boldTextColor,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.bio ?? 'This is placeholder text only, intended for visual demonstration purposes only. The content here is not meant to convey any specific information.',
                      style: context.text.bodyMedium?.copyWith(
                        color: AppColors.neutral600,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Interests Section
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFEEEEEE),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Interests',
                      style: context.text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.boldTextColor,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildInterestChip('Business'),
                        _buildInterestChip('Design'),
                        _buildInterestChip('Technology'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, HomeController homeController) {
    // If already friends (accepted connection)
    if (_connectionStatus == 'accepted') {
      return ElevatedButton.icon(
        onPressed: () async {
          final confirm = await Get.dialog<bool>(
            AlertDialog(
              title: const Text('Remove Connection'),
              content: Text(
                'Are you sure you want to remove ${widget.name} from your connections?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Get.back(result: false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Get.back(result: true),
                  child: const Text(
                    'Remove',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          );

          if (confirm == true) {
            await _removeConnection();
          }
        },
        icon: const Icon(Icons.check_circle, size: 20),
        label: const Text('Friends'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.purpleButton,
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
      );
    }

    // If pending request
    if (_connectionStatus == 'pending') {
      return ElevatedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.schedule, size: 20),
        label: const Text('Request Sent'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey.shade300,
          foregroundColor: Colors.grey.shade600,
          padding: const EdgeInsets.symmetric(vertical: 16),
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
      );
    }

    // If no connection, show Connect button
    return ElevatedButton.icon(
      onPressed: () async {
        await homeController.sendConnectionRequest(widget.userId);
        await _checkConnectionStatus();
      },
      icon: const Icon(Icons.person_add, size: 20),
      label: const Text('Connect'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.purpleButton,
        foregroundColor: AppColors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        elevation: 0,
        shadowColor: AppColors.purpleButton.withOpacity(0.3),
      ),
    );
  }

  Widget _buildInterestChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.neutral100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE0E0E0),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: AppColors.boldTextColor,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
