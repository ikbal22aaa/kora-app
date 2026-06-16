import 'package:flutter/material.dart';
import '../config/colors.dart';

class UserCard extends StatelessWidget {
  final String name;
  final String? subtitle;
  final String? role;
  final double rating;
  final String? imageUrl;
  final VoidCallback? onTap;
  final String? age;
  final String? wilaya;
  final String? position;

  const UserCard({
    super.key,
    required this.name,
    this.subtitle,
    this.role,
    this.rating = 0.0,
    this.imageUrl,
    this.onTap,
    this.age,
    this.wilaya,
    this.position,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (position != null || wilaya != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            if (position != null) ...[
                              Icon(Icons.sports_soccer, size: 14, color: AppColors.primary),
                              const SizedBox(width: 4),
                              Text(position!, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                            ],
                            if (position != null && wilaya != null) const SizedBox(width: 12),
                            if (wilaya != null) ...[
                              Icon(Icons.location_on, size: 14, color: AppColors.gray400),
                              const SizedBox(width: 4),
                              Text(wilaya!, style: const TextStyle(fontSize: 13, color: AppColors.gray500)),
                            ],
                          ],
                        ),
                      ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (age != null)
                      Text(
                        '$age ans',
                        style: const TextStyle(fontSize: 13, color: AppColors.gray500),
                      ),
                  ],
                ),
              ),
              if (role != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.roleColor(role!).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    role![0].toUpperCase() + role!.substring(1),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.roleColor(role!),
                    ),
                  ),
                ),
              if (rating > 0) ...[
                const SizedBox(width: 8),
                Column(
                  children: [
                    Icon(Icons.star, color: AppColors.warning, size: 20),
                    Text(
                      rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.warning,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: AppColors.gray400),
            ],
          ),
        ),
      ),
    );
  }
}
