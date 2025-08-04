import 'package:flutter/material.dart';
import '../../../../models/user_model.dart';

class CustomerInfoCard extends StatelessWidget {
  final UserModel user;
  const CustomerInfoCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(radius: 30, backgroundImage: NetworkImage(user.profilePicture)),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.fullName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(user.email),
                const SizedBox(height: 8),
                Text("Tên: ${user.username}"),
                Text("Số điện thoại: ${user.formattedPhoneNumber}"),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
