import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/extensions/context_extension.dart';
import '../../../../domain/entities/mart.dart';
import '../../../../domain/entities/scanned_receipt.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/error_view.dart';
import '../bloc/saved_recipes_bloc.dart';

class SavedRecipesPage extends StatelessWidget {
  const SavedRecipesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SavedRecipesBloc>()..add(const SavedRecipesLoadEvent()),
      child: const _SavedRecipesView(),
    );
  }
}

class _SavedRecipesView extends StatelessWidget {
  const _SavedRecipesView();

  void _reloadWithFilter(BuildContext context, String? martId) {
    context.read<SavedRecipesBloc>().add(SavedRecipesLoadEvent(martId: martId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SavedRecipesBloc, SavedRecipesState>(
      listener: (context, state) {
        if (state is SavedRecipesError) {
          context.showSnackBar(state.message, isError: true);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Browse receipts'),
            centerTitle: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  state is SavedRecipesLoaded
                      ? '${state.receipts.length} receipts'
                      : '',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          body: switch (state) {
            SavedRecipesInitial() => const AppLoading(),
            SavedRecipesLoading() => const AppLoading(),
            SavedRecipesError(:final message) => ErrorView(
              message: message,
              onRetry: () => _reloadWithFilter(context, null),
            ),
            SavedRecipesLoaded(
              :final receipts,
              :final marts,
              :final filterMartId,
            ) =>
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Row(
                      children: [
                        Icon(
                          Icons.store_outlined,
                          size: 18,
                          color: AppColors.primary.withValues(alpha: 0.9),
                        ),
                        const Gap(8),
                        const Text(
                          'Filter by mart',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _MartFilterChips(
                    marts: marts,
                    selectedMartId: filterMartId,
                    onSelect: (id) => _reloadWithFilter(context, id),
                  ),
                  Expanded(
                    child: receipts.isEmpty
                        ? _EmptyState(filterMartId: filterMartId)
                        : RefreshIndicator(
                            color: AppColors.primary,
                            onRefresh: () async =>
                                _reloadWithFilter(context, filterMartId),
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                8,
                                20,
                                100,
                              ),
                              itemCount: receipts.length,
                              separatorBuilder: (_, __) => const Gap(10),
                              itemBuilder: (context, i) =>
                                  _ReceiptTile(receipt: receipts[i]),
                            ),
                          ),
                  ),
                ],
              ),
            _ => const SizedBox.shrink(),
          },
        );
      },
    );
  }
}

class _MartFilterChips extends StatelessWidget {
  const _MartFilterChips({
    required this.marts,
    required this.selectedMartId,
    required this.onSelect,
  });

  final List<Mart> marts;
  final String? selectedMartId;
  final void Function(String? martId) onSelect;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        child: SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: const Text('All'),
                  selected: selectedMartId == null,
                  onSelected: (_) => onSelect(null),
                  selectedColor: AppColors.primaryLight,
                  checkmarkColor: AppColors.primary,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selectedMartId == null
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              ...marts.map(
                (m) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: _MartChipAvatar(logoUrl: m.logoUrl),
                    label: Text(m.name),
                    selected: selectedMartId == m.id,
                    onSelected: (_) => onSelect(m.id),
                    selectedColor: AppColors.primaryLight,
                    checkmarkColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: selectedMartId == m.id
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MartChipAvatar extends StatelessWidget {
  const _MartChipAvatar({required this.logoUrl});

  final String logoUrl;

  @override
  Widget build(BuildContext context) {
    final url = logoUrl.trim();
    if (url.isEmpty) return const SizedBox.shrink();

    return CircleAvatar(
      radius: 14,
      backgroundColor: AppColors.primaryLight,
      child: ClipOval(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            fadeInDuration: Duration.zero,
            fadeOutDuration: Duration.zero,
            placeholder: (_, __) => const Icon(
              Icons.store_rounded,
              size: 14,
              color: AppColors.primary,
            ),
            errorWidget: (_, __, ___) => const Icon(
              Icons.store_rounded,
              size: 14,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ReceiptTile extends StatelessWidget {
  const _ReceiptTile({required this.receipt});
  final ScannedReceipt receipt;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(Routes.receiptDetail, extra: receipt),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1B6EF3).withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                clipBehavior: Clip.antiAlias,
                child: receipt.imageUrl.trim().isEmpty
                    ? const Icon(
                        Icons.receipt_long_rounded,
                        color: AppColors.primary,
                        size: 24,
                      )
                    : CachedNetworkImage(
                        imageUrl: receipt.imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => const Icon(
                          Icons.receipt_long_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                        errorWidget: (_, __, ___) => const Icon(
                          Icons.receipt_long_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
              ),
              const Gap(14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      receipt.displayTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Gap(4),
                    Text(
                      receipt.date.isNotEmpty ? receipt.date : 'No date',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (receipt.martName.trim().isNotEmpty) ...[
                      const Gap(4),
                      Row(
                        children: [
                          Icon(
                            Icons.store_mall_directory_outlined,
                            size: 14,
                            color: AppColors.primary.withValues(alpha: 0.9),
                          ),
                          const Gap(4),
                          Expanded(
                            child: Text(
                              receipt.martName.trim(),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const Gap(4),
                    Text(
                      '${receipt.items.length} items',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
              if (receipt.currency.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    receipt.currency,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({this.filterMartId});

  final String? filterMartId;

  @override
  Widget build(BuildContext context) {
    final filtered = filterMartId?.isNotEmpty ?? false;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🧾', style: TextStyle(fontSize: 64)),
            const Gap(20),
            Text(
              filtered ? 'No receipts for this mart' : 'No receipts yet',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const Gap(8),
            Text(
              filtered
                  ? 'Try another mart or choose All.'
                  : 'Scan a receipt, assign a mart when saving, then browse here.',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
