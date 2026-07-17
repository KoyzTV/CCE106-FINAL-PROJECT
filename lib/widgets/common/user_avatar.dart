import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';

class UserAvatar extends StatelessWidget {
  final String imageUrl;
  final String name;
  final double radius;

  const UserAvatar({
    super.key,
    required this.imageUrl,
    required this.name,
    this.radius = 20,
  });

  String get _initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts.last.characters.first)
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final diameter = radius * 2;

    final accent = context.colors.primary;

    return CircleAvatar(
      radius: radius,
      backgroundColor: accent.withOpacity(0.12),
      child: ClipOval(
        child: imageUrl.isEmpty
            ? _buildFallback(accent)
            : CachedNetworkImage(
                imageUrl: imageUrl,
                width: diameter,
                height: diameter,
                fit: BoxFit.cover,
                placeholder: (_, __) => _buildFallback(accent),
                errorWidget: (_, __, ___) => _buildFallback(accent),
              ),
      ),
    );
  }

  Widget _buildFallback(Color accent) {
    final initials = _initials;
    if (initials.isEmpty) {
      return Icon(Icons.person, size: radius, color: accent);
    }
    return Center(
      child: Text(
        initials,
        style: AppTypography.labelMedium.copyWith(
          color: accent,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.7,
        ),
      ),
    );
  }
}
