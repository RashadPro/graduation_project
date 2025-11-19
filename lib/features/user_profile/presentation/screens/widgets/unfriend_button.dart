import 'package:get/get.dart';
import 'package:nudge/core/extension/extensions.dart';

class UnfriendButton extends StatelessWidget {
  const UnfriendButton({
    super.key,
    required this.onUnfriend,
    this.userName,
  });

  final VoidCallback onUnfriend;
  final String? userName;

  @override
  Widget build(BuildContext context) {
    return AppOutlinedButton(
      leading: Assets.images.profileAdd.svg(
        height: 24,
        width: 24,
        colorFilter: ColorFilter.mode(
          AppColors.foundationPrimary500,
          BlendMode.srcIn,
        ),
      ),
      onPressed: () async {
        final confirm = await Get.dialog<bool>(
          AlertDialog(
            title: Text(
              'Remove Connection',
              style: context.text.headlineSmall!.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            content: Text(
              userName != null
                  ? 'Are you sure you want to remove $userName from your connections?'
                  : 'Are you sure you want to remove this connection?',
              style: context.text.bodyLarge,
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: AppColors.titleColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Get.back(result: true),
                child: Text(
                  'Remove',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );

        if (confirm == true) {
          onUnfriend();
        }
      },
      text: "Friends",
      height: 48,
      width: 150,
      borderColor: AppColors.foundationPrimary500,
      textColor: AppColors.foundationPrimary500,
    );
  }
}
