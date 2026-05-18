import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/income.dart';
import '../bloc/income_bloc.dart';

class IncomePage extends StatelessWidget {
  const IncomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<IncomeBloc>()..add(const IncomeLoadEvent()),
      child: const _IncomeView(),
    );
  }
}

class _IncomeView extends StatelessWidget {
  const _IncomeView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Income'), centerTitle: false),
      body: BlocBuilder<IncomeBloc, IncomeState>(
        builder: (context, state) {
          return switch (state) {
            IncomeInitial() => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
            IncomeLoading() => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
            IncomeError(:final message) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Material(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.cloud_off_outlined,
                            size: 48,
                            color: AppColors.textHint.withValues(alpha: 0.9),
                          ),
                          const Gap(16),
                          const Text(
                            'Couldn’t load income',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const Gap(10),
                          Text(
                            message,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.45,
                              color: AppColors.textSecondary.withValues(
                                alpha: 0.95,
                              ),
                            ),
                          ),
                          const Gap(20),
                          FilledButton(
                            onPressed: () => context.read<IncomeBloc>().add(
                              const IncomeLoadEvent(),
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            IncomeLoaded(:final incomes, :final summary) => RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                context.read<IncomeBloc>().add(const IncomeLoadEvent());
                await context.read<IncomeBloc>().stream.firstWhere(
                  (s) => s is IncomeLoaded || s is IncomeError,
                );
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                children: [
                  FilledButton.icon(
                    onPressed: () async {
                      final added = await context.push<bool>(Routes.addIncome);
                      if (context.mounted && added == true) {
                        context.read<IncomeBloc>().add(const IncomeLoadEvent());
                      }
                    },
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add income'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                  const Gap(20),
                  _StatsRow(summary: summary),
                  const Gap(24),
                  const Text(
                    'Your income',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Gap(10),
                  if (incomes.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Text(
                        'No income yet. Tap “Add income” to record salary, freelance pay, or other money in.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                    )
                  else
                    ...incomes.map((e) => _IncomeTile(income: e)),
                ],
              ),
            ),
          };
        },
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.summary});

  final IncomeSummary summary;

  String _fmt(double v) {
    if ((v - v.roundToDouble()).abs() < 1e-6) {
      return v.round().toString();
    }
    return v.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Total recorded',
                value: _fmt(summary.totalAll),
                icon: Icons.account_balance_wallet_outlined,
              ),
            ),
            const Gap(10),
            Expanded(
              child: _StatCard(
                label: 'Entries',
                value: '${summary.count}',
                icon: Icons.list_alt_rounded,
              ),
            ),
            const Gap(10),
            Expanded(
              child: _StatCard(
                label: 'Monthly (recurring)',
                value: _fmt(summary.monthlyRecurring),
                icon: Icons.calendar_month_outlined,
              ),
            ),
          ],
        ),
        const Gap(10),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Linked from expenses',
                value: _fmt(summary.totalSpentLinked),
                icon: Icons.receipt_long_outlined,
              ),
            ),
            const Gap(10),
            Expanded(
              child: _StatCard(
                label: 'Remaining after expenses',
                value: _fmt(summary.remainingAcrossIncomes),
                icon: Icons.savings_outlined,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outline.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const Gap(8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const Gap(2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary.withValues(alpha: 0.95),
              height: 1.2,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _IncomeTile extends StatelessWidget {
  const _IncomeTile({required this.income});

  final Income income;

  String _fmtAmount(double v) {
    if ((v - v.roundToDouble()).abs() < 1e-6) {
      return v.round().toString();
    }
    return v.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      income.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    income.amount,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const Gap(6),
              Text(
                Income.recurrenceLabel(income.recurrence),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              if (income.spentLinked > 0) ...[
                const Gap(8),
                Text(
                  'Linked expenses: ${_fmtAmount(income.spentLinked)} · Remaining: ${_fmtAmount(income.remainingAfterExpenses)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary.withValues(alpha: 0.95),
                    height: 1.35,
                  ),
                ),
              ],
              if (income.description.trim().isNotEmpty) ...[
                const Gap(6),
                Text(
                  income.description.trim(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textHint.withValues(alpha: 0.95),
                    height: 1.35,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
