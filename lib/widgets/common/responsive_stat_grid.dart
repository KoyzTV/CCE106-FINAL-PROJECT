import 'package:flutter/material.dart';
import '../../utils/responsive.dart';

class ResponsiveStatGrid extends StatelessWidget {
  final List<Widget> children;
  final int tabletColumns;
  final int desktopColumns;
  final double mobileAspectRatio;
  final double narrowMobileAspectRatio;
  final double tabletAspectRatio;
  final double desktopAspectRatio;

  const ResponsiveStatGrid({
    super.key,
    required this.children,
    this.tabletColumns = 2,
    this.desktopColumns = 4,
    this.mobileAspectRatio = 1.5,
    this.narrowMobileAspectRatio = 1.35,
    this.tabletAspectRatio = 1.5,
    this.desktopAspectRatio = 1.5,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = Responsive.valueWidth<int>(
          width,
          mobile: 1,
          tablet: tabletColumns,
          desktop: desktopColumns,
        );
        final aspectRatio = Responsive.isMobileWidth(width)
            ? (width < 380 ? narrowMobileAspectRatio : mobileAspectRatio)
            : Responsive.isTabletWidth(width)
                ? tabletAspectRatio
                : desktopAspectRatio;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: aspectRatio,
          children: children,
        );
      },
    );
  }
}
