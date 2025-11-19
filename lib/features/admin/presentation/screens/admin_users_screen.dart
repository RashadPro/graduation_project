import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/admin/presentation/controllers/admin_controller.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminController());

    return CustomScaffold(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Panel'),
          backgroundColor: AppColors.foundationPrimary500,
          foregroundColor: Colors.white,
        ),
        body: Obx(() {
          if (!controller.isAdmin.value) {
            return const Center(
              child: Text(
                'Access Denied\nYou do not have admin privileges',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.red),
              ),
            );
          }

          return Column(
            children: [
              // Stats Section
              Container(
                padding: const EdgeInsets.all(16),
                color: AppColors.foundationPrimary50,
                child: Obx(() {
                  final stats = controller.stats.value;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatCard(
                        'Total Users',
                        '${stats['total'] ?? 0}',
                        Icons.people,
                        Colors.blue,
                      ),
                      _buildStatCard(
                        'Verified',
                        '${stats['verified'] ?? 0}',
                        Icons.verified,
                        Colors.green,
                      ),
                      _buildStatCard(
                        'Admins',
                        '${stats['admins'] ?? 0}',
                        Icons.admin_panel_settings,
                        Colors.purple,
                      ),
                    ],
                  );
                }),
              ),

              // Search Bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search users...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: controller.searchUsers,
                ),
              ),

              // Users List
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final users = controller.users;
                  if (users.isEmpty) {
                    return const Center(
                      child: Text('No users found'),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: controller.loadUsers,
                    child: ListView.builder(
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        final user = users[index];
                        return _buildUserCard(context, user, controller);
                      },
                    ),
                  );
                }),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(BuildContext context, Map<String, dynamic> user, AdminController controller) {
    final firstName = user['first_name'] ?? '';
    final lastName = user['last_name'] ?? '';
    final name = '$firstName $lastName'.trim();
    final email = user['email'] ?? '';
    final role = user['role'] ?? 'user';
    final isVerified = user['is_verified'] ?? false;
    final profileImage = user['profile_image'];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          radius: 25,
          backgroundImage: profileImage != null && profileImage.isNotEmpty
              ? CachedNetworkImageProvider(profileImage)
              : null,
          child: profileImage == null || profileImage.isEmpty
              ? const Icon(Icons.person)
              : null,
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                name.isEmpty ? email : name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            if (isVerified)
              const Icon(Icons.verified, color: Colors.blue, size: 16),
            const SizedBox(width: 4),
            _buildRoleBadge(role),
          ],
        ),
        subtitle: Text(email),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            switch (value) {
              case 'make_admin':
                controller.updateUserRole(user['id'], 'admin');
                break;
              case 'make_user':
                controller.updateUserRole(user['id'], 'user');
                break;
              case 'verify':
                controller.toggleUserVerification(user['id'], isVerified);
                break;
              case 'ban':
                if (role == 'banned') {
                  controller.unbanUser(user['id']);
                } else {
                  controller.banUser(user['id'], name.isEmpty ? email : name);
                }
                break;
              case 'delete':
                controller.deleteUser(user['id'], name.isEmpty ? email : name);
                break;
            }
          },
          itemBuilder: (context) => [
            if (role != 'admin')
              const PopupMenuItem(
                value: 'make_admin',
                child: Row(
                  children: [
                    Icon(Icons.admin_panel_settings, size: 20),
                    SizedBox(width: 8),
                    Text('Make Admin'),
                  ],
                ),
              ),
            if (role == 'admin')
              const PopupMenuItem(
                value: 'make_user',
                child: Row(
                  children: [
                    Icon(Icons.person, size: 20),
                    SizedBox(width: 8),
                    Text('Make User'),
                  ],
                ),
              ),
            PopupMenuItem(
              value: 'verify',
              child: Row(
                children: [
                  Icon(
                    isVerified ? Icons.cancel : Icons.verified,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(isVerified ? 'Unverify' : 'Verify'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'ban',
              child: Row(
                children: [
                  Icon(
                    role == 'banned' ? Icons.check_circle : Icons.block,
                    size: 20,
                    color: role == 'banned' ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  Text(role == 'banned' ? 'Unban' : 'Ban'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleBadge(String role) {
    Color color;
    String label;

    switch (role) {
      case 'admin':
        color = Colors.purple;
        label = 'Admin';
        break;
      case 'banned':
        color = Colors.red;
        label = 'Banned';
        break;
      default:
        color = Colors.grey;
        label = 'User';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
