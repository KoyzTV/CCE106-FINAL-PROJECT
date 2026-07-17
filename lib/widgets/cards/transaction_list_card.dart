import 'package:flutter/material.dart';
import '../../models/transaction_model.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../utils/helpers.dart';
import '../common/status_badge.dart';

class TransactionListCard extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback onTap;

  const TransactionListCard({
    super.key,
    required this.transaction,
    required this.onTap,
    required bool compact,
  });

  @override
  Widget build(BuildContext context) {
    final isRefund = transaction.type == TransactionType.refund;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: context.colors.outlineVariant.withOpacity(0.3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color:
                      (isRefund ? context.colors.error : context.colors.primary)
                          .withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isRefund
                      ? Icons.replay_outlined
                      : Icons.receipt_long_outlined,
                  color:
                      isRefund ? context.colors.error : context.colors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '#${transaction.orderNumber}',
                      style: AppTypography.bodyMedium.copyWith(
                        color: context.colors.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${transaction.cashierName} • ${Helpers.formatDateTime(transaction.createdAt)}',
                      style: AppTypography.labelMedium
                          .copyWith(color: context.colors.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${isRefund ? '-' : ''}${Helpers.formatCurrency(transaction.totalAmount)}',
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isRefund
                          ? context.colors.error
                          : context.colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  StatusBadge(
                    label: transaction.type.name,
                    isSuccess: !isRefund,
                    isError: isRefund,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
