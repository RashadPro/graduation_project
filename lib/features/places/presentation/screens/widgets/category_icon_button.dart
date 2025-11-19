import 'package:nudge/core/extension/extensions.dart';

class CategoryIconButton extends StatelessWidget {
  const CategoryIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primaryContainerColor.withValues(alpha: 0.1)
                  : AppColors.neutral25,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? AppColors.primaryContainerColor
                    : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Icon(
              icon,
              size: 28,
              color: isSelected
                  ? AppColors.primaryContainerColor
                  : const Color(0xFFFF6B6B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: context.text.labelSmall?.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isSelected
                  ? AppColors.boldTextColor
                  : const Color(0xFF8F9AB0),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
