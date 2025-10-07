import 'package:app/ui/widget/text_input_field.dart';
import 'package:flutter/material.dart';
import 'package:style/colors.dart';

class SendMessageCard extends StatelessWidget {
  const SendMessageCard({
    super.key,
    required this.controller,
    required this.send,
  });

  final TextEditingController controller;
  final Function() send;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      color: AppColors.primaryColor.shade50,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextInputField(
                controller: controller,
                hint: 'Message',
                suffixIcon: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.attach_file),
                ),
                type: TextInputType.text,
              ),
            ),
          ),
          IconButton(
            onPressed: send,
            icon: const Icon(Icons.send, color: AppColors.primaryColor),
          ),
        ],
      ),
    );
  }
}
