import 'package:flutter/material.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';

class PaginationControls extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  const PaginationControls({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 1) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 520;

          return Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton.icon(
                onPressed: currentPage > 1
                    ? () => onPageChanged(currentPage - 1)
                    : null,
                icon: const Icon(Icons.chevron_left, size: 20),
                label: Text(compact ? 'Prev' : 'Previous'),
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.primary,
                  disabledForegroundColor: context.colors.outlineVariant,
                ),
              ),
              ...List.generate(totalPages, (index) {
                final page = index + 1;
                final isSelected = page == currentPage;
                return InkWell(
                  onTap: () => onPageChanged(page),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color:
                          isSelected ? context.colors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? context.colors.primary
                            : context.colors.outlineVariant.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$page',
                      style: AppTypography.labelMedium.copyWith(
                        color: isSelected ? context.colors.onPrimary : context.colors.onSurface,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }),
              TextButton.icon(
                onPressed: currentPage < totalPages
                    ? () => onPageChanged(currentPage + 1)
                    : null,
                icon: const Icon(Icons.chevron_right, size: 20),
                label: Text(compact ? 'Next' : 'Next'),
                iconAlignment: IconAlignment.end,
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.primary,
                  disabledForegroundColor: context.colors.outlineVariant,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
