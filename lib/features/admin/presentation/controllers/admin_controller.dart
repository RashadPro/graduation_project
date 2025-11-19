import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/features/admin/data/services/admin_service.dart';

class AdminController extends GetxController {
  final AdminService _adminService = AdminService();

  final RxBool isLoading = false.obs;
  final RxBool isAdmin = false.obs;
  final RxList<Map<String, dynamic>> users = <Map<String, dynamic>>[].obs;
  final Rx<Map<String, dynamic>> stats = Rx<Map<String, dynamic>>({});
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    checkAdminStatus();
  }

  Future<void> checkAdminStatus() async {
    try {
      isAdmin.value = await _adminService.isAdmin();
      if (isAdmin.value) {
        await loadUsers();
        await loadStats();
      }
    } catch (e) {
      print('Error checking admin status: $e');
    }
  }

  Future<void> loadUsers() async {
    try {
      isLoading.value = true;
      final result = await _adminService.getAllUsers(
        searchQuery: searchQuery.value.isEmpty ? null : searchQuery.value,
      );
      users.value = result;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load users: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadStats() async {
    try {
      stats.value = await _adminService.getUserStats();
    } catch (e) {
      print('Error loading stats: $e');
    }
  }

  Future<void> updateUserRole(String userId, String role) async {
    try {
      await _adminService.updateUserRole(userId, role);
      Get.snackbar(
        'Success',
        'User role updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      await loadUsers();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update user role: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> toggleUserVerification(String userId, bool currentStatus) async {
    try {
      await _adminService.toggleUserVerification(userId, !currentStatus);
      Get.snackbar(
        'Success',
        'User verification updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      await loadUsers();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update user verification: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> banUser(String userId, String userName) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Ban User'),
        content: Text('Are you sure you want to ban $userName?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text(
              'Ban',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _adminService.banUser(userId);
        Get.snackbar(
          'Success',
          'User banned successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        await loadUsers();
      } catch (e) {
        Get.snackbar(
          'Error',
          'Failed to ban user: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  Future<void> unbanUser(String userId) async {
    try {
      await _adminService.unbanUser(userId);
      Get.snackbar(
        'Success',
        'User unbanned successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      await loadUsers();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to unban user: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> deleteUser(String userId, String userName) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete User'),
        content: Text(
          'Are you sure you want to permanently delete $userName? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _adminService.deleteUserPermanently(userId);
        Get.snackbar(
          'Success',
          'User deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        await loadUsers();
      } catch (e) {
        Get.snackbar(
          'Error',
          'Failed to delete user: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  void searchUsers(String query) {
    searchQuery.value = query;
    loadUsers();
  }
}
