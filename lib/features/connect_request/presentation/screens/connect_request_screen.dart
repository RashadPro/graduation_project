import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/connect_request/presentation/screens/request_detail_screen.dart';
import 'package:nudge/features/connect_request/presentation/screens/widgets/request_button.dart';
import 'package:get/get.dart';
import 'package:nudge/features/home/presentation/controllers/home_controller.dart';

class ConnectionRequest {
  final String name;
  final String avatarUrl;
  final bool isLiveAtSameEvent;
  final bool isConnectionRequest;
  final String timestamp;

  ConnectionRequest({
    required this.name,
    required this.avatarUrl,
    this.isLiveAtSameEvent = false,
    this.isConnectionRequest = true,
    this.timestamp = 'Just now',
  });
}

class ConnectRequestScreen extends StatelessWidget {
  const ConnectRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final home = Get.find<HomeController>();
    final conn = home.connectionService;
    return CustomScaffold(
      child: AppScaffold(
        appBar: CustomAppBar(
          centerTitle: false,
          title: 'Notifications',
          onTap: () => Navigator.pop(context),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: GestureDetector(
                onTap: () {
                  Get.to(RequestDetailScreen());
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Connect Requests',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Approve or deny your requests',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    Obx(() {
                      final count = home.pendingRequestsCount.value;
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          color: AppColors.foundation500,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          count > 99 ? '99+' : '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const Divider(height: 32),
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: home.pendingRequestsStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final items = snapshot.data ?? [];
                  if (items.isEmpty) {
                    return const Center(
                      child: Text(
                        'No pending requests',
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final row = items[index];
                      final profile = row['profile'] ?? {};
                      final firstName = profile['first_name'] ?? '';
                      final lastName = profile['last_name'] ?? '';
                      final name = '$firstName $lastName'.trim();
                      final email = profile['email'] ?? '';
                      final profileImage = profile['profile_image'];
                      final createdAt = DateTime.parse(row['created_at'] as String);
                      
                      return Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: const BoxDecoration(color: AppColors.transparent),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  backgroundImage: profileImage != null && profileImage.isNotEmpty
                                      ? NetworkImage(profileImage)
                                      : null,
                                  radius: 24,
                                  child: profileImage == null || profileImage.isEmpty
                                      ? const Icon(Icons.person)
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: name.isEmpty ? email : name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const TextSpan(
                                          text: ' wants to connect with you.',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 27.0),
                                  child: Text(
                                    timeAgo(createdAt),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            RequestButton(
                              onAccept: () async {
                                await conn.acceptRequest(row['id']);
                              },
                              onReject: () async {
                                await conn.rejectRequest(row['id']);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String timeAgo(DateTime dateTime) {
  final diff = DateTime.now().difference(dateTime);
  if (diff.inSeconds < 60) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} mins';
  if (diff.inHours < 24) return '${diff.inHours} hrs';
  return '${diff.inDays} d';
}
