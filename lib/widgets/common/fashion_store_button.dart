import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

enum FashionStoreButtonVariant { primary, secondary, outlined }

class FashionStoreButton extends StatelessWidget {
  const FashionStoreButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = FashionStoreButtonVariant.primary,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final FashionStoreButtonVariant variant;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Widget content = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 18),
                const SizedBox(width: 8),
              ],
              Text(label),
            ],
          );

    switch (variant) {
      case FashionStoreButtonVariant.primary:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            child: content,
          ),
        );
      case FashionStoreButtonVariant.secondary:
        return SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: AppColors.text,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: isLoading ? null : onPressed,
            child: content,
          ),
        );
      case FashionStoreButtonVariant.outlined:
        return SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            child: content,
          ),
        );
    }
  }
}
