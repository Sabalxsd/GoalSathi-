import 'package:flutter/material.dart';

class SocialMediaCard extends StatelessWidget {
  final String? imagePath;
  final String label;

  const SocialMediaCard({super.key, this.imagePath, required this.label});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70,
      child: Card(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              imagePath ?? "",
              height: 40,
              width: 40,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.share, size: 28),
            ),
            const SizedBox(width: 15),
            Text(label),
          ],
        ),
      ),
    );
  }
}
