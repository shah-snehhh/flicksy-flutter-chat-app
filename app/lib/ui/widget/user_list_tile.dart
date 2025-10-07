import 'package:flutter/material.dart';
import 'package:style/colors.dart';

class UserListTile extends StatelessWidget {
  const UserListTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.child,
    required this.onTap,
    required this.backgroundImage,
  });

  final ImageProvider<Object>? backgroundImage;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final Widget? child;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: Colors.grey.shade50,
      shape: Border(
        bottom: BorderSide(color: AppColors.primaryDisabledColor.shade300),
      ),
      leading: CircleAvatar(
        backgroundImage: backgroundImage,
        backgroundColor: AppColors.primaryDisabledColor.shade200,
        child: child,
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium,
        maxLines: 1,
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodyMedium,
        maxLines: 1,
      ),
      onTap: onTap,
      trailing: trailing,
    );
  }
}
