import 'package:flutter/material.dart';
import 'package:style/colors.dart';

class AppAlertDialog extends StatelessWidget {
  const AppAlertDialog({
    super.key,
    required this.title,
    required this.subTitle,
    required this.confirmButtonText,
    required this.onConfirm,
  });

  final String title;
  final String subTitle;
  final String confirmButtonText;
  final Function() onConfirm;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.secondaryBackgroundColor.shade200,
      title: Text(title),
      content: Text(subTitle, style: Theme.of(context).textTheme.bodyMedium),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            backgroundColor: AppColors.primaryForegroundColor,
            foregroundColor: Colors.black,
          ),
          child: const Text('Cancel'),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        TextButton(
          style: TextButton.styleFrom(
            backgroundColor: AppColors.primaryForegroundColor,
            foregroundColor: Colors.black,
          ),
          onPressed: onConfirm,
          child: Text(confirmButtonText),
        ),
      ],
    );
  }
}
