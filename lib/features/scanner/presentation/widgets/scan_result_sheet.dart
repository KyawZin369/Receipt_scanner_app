import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/income.dart';
import '../../../../domain/entities/mart.dart';
import '../../../../domain/entities/scanned_receipt.dart';
import '../../../../domain/usecases/get_incomes_usecase.dart';
import '../../../../domain/usecases/get_marts_usecase.dart';
import '../bloc/scanner_bloc.dart';

/// Bottom sheet after a successful scan: review line items, optionally assign a mart, then save.
class ScanResultSheet {
  ScanResultSheet._();

  static Future<void> show(BuildContext context, ScannedReceipt receipt) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<ScannerBloc>(),
        child: _ScanResultSheetBody(receipt: receipt),
      ),
    );
  }
}

class _ScanResultSheetBody extends StatefulWidget {
  const _ScanResultSheetBody({required this.receipt});

  final ScannedReceipt receipt;

  @override
  State<_ScanResultSheetBody> createState() => _ScanResultSheetBodyState();
}

class _ScanResultSheetBodyState extends State<_ScanResultSheetBody> {
  List<Mart> _marts = [];
  List<Income> _incomes = [];
  bool _loadingMarts = true;
  bool _loadingIncomes = true;
  String? _selectedMartId;
  String? _selectedIncomeId;

  @override
  void initState() {
    super.initState();
    _loadMartsAndIncomes();
  }

  Future<void> _loadMartsAndIncomes() async {
    final martsResult = await sl<GetMartsUseCase>().call();
    final incomesResult = await sl<GetIncomesUseCase>().call();
    if (!mounted) return;
    setState(() {
      _loadingMarts = false;
      _marts = martsResult.fold((_) => <Mart>[], (list) => list);
      _loadingIncomes = false;
      _incomes = incomesResult.fold((_) => <Income>[], (list) => list);
    });
  }

  String _expenseTotalForIncomeLink(ScannedReceipt r) {
    final t = r.totalAmount.trim();
    if (t.isNotEmpty) return t;
    var sum = 0.0;
    for (final line in r.items) {
      sum += _parsePriceForLink(line.price);
    }
    if ((sum - sum.roundToDouble()).abs() < 1e-9) {
      return sum.round().toString();
    }
    return sum.toStringAsFixed(2);
  }

  double _parsePriceForLink(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9.]'), '');
    if (cleaned.isEmpty) return 0.0;
    final firstDot = cleaned.indexOf('.');
    final normalized = firstDot == -1
        ? cleaned
        : cleaned.substring(0, firstDot + 1) +
            cleaned.substring(firstDot + 1).replaceAll('.', '');
    return double.tryParse(normalized) ?? 0.0;
  }

  void _onSave() {
    final bloc = context.read<ScannerBloc>();
    Navigator.of(context).pop();
    Mart? selectedMart;
    final id = _selectedMartId;
    if (id != null) {
      for (final m in _marts) {
        if (m.id == id) {
          selectedMart = m;
          break;
        }
      }
    }
    final incomeId = (_selectedIncomeId ?? '').trim();
    final subtract = incomeId.isNotEmpty;
    final totalStr = _expenseTotalForIncomeLink(widget.receipt);
    final toSave = widget.receipt.copyWith(
      martId: id ?? '',
      martName: selectedMart?.name ?? '',
      linkedIncomeId: subtract ? incomeId : '',
      linkedIncomeAmount: subtract ? totalStr : '',
    );
    bloc.add(ScannerSaveExpenseEvent(toSave));
  }

  @override
  Widget build(BuildContext context) {
    final receipt = widget.receipt;
    final visibleWarnings = receipt.warnings
        .where((w) => !w.toLowerCase().contains('skipped'))
        .toList();
    return DraggableScrollableSheet(
      initialChildSize: 0.68,
      minChildSize: 0.35,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Gap(20),

            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.primary,
                    size: 28,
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
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.2,
                        ),
                      ),
                      if (receipt.date.isNotEmpty) ...[
                        const Gap(4),
                        Text(
                          receipt.date,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      if (receipt.phone.trim().isNotEmpty) ...[
                        const Gap(4),
                        Text(
                          receipt.phone.trim(),
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const Gap(20),

            if (visibleWarnings.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFFFC107).withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: Colors.amber.shade800,
                      size: 22,
                    ),
                    const Gap(10),
                    Expanded(
                      child: Text(
                        visibleWarnings.join('\n'),
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.amber.shade900,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(16),
            ],

            _TotalsCard(receipt: receipt),
            const Gap(20),

            Text(
              'Line items (${receipt.items.length})',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const Gap(10),

            if (receipt.items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'No line items detected.\nTry a clearer photo or different angle.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ),
              )
            else
              ...receipt.items.map(
                (line) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              line.product.isNotEmpty ? line.product : '—',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                                height: 1.35,
                              ),
                            ),
                          ),
                          const Gap(12),
                          Text(
                            line.priceWithCurrency.isNotEmpty
                                ? line.priceWithCurrency
                                : (receipt.currency.isNotEmpty
                                      ? '${line.price} ${receipt.currency}'
                                      : line.price),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          if (line.needsReview) ...[
                            const Gap(6),
                            Icon(
                              Icons.flag_outlined,
                              size: 18,
                              color: Colors.amber.shade800,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            if (receipt.rawText.trim().isNotEmpty) ...[
              const Gap(8),
              Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: const Text(
                    'Raw OCR text',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SelectableText(
                        receipt.rawText,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.4,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const Gap(16),
            Text(
              'Mart',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const Gap(6),
            Text(
              'Link this receipt to a store (one mart can have many receipts).',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary.withValues(alpha: 0.95),
                height: 1.35,
              ),
            ),
            const Gap(10),
            if (_loadingMarts)
              const LinearProgressIndicator(minHeight: 2)
            else
              InputDecorator(
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: AppColors.outline.withValues(alpha: 0.6),
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String?>(
                    isExpanded: true,
                    value: _selectedMartId,
                    hint: const Text('None'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Not linked to a mart'),
                      ),
                      ..._marts.map(
                        (m) => DropdownMenuItem<String?>(
                          value: m.id,
                          child: Text(m.name, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => _selectedMartId = v),
                  ),
                ),
              ),

            const Gap(16),
            Text(
              'Income (optional)',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const Gap(6),
            Text(
              'Choose an income to count this receipt against, or leave “Don’t subtract” so your income totals stay unchanged.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary.withValues(alpha: 0.95),
                height: 1.35,
              ),
            ),
            const Gap(10),
            if (_loadingIncomes)
              const LinearProgressIndicator(minHeight: 2)
            else if (_incomes.isEmpty)
              Text(
                'No income entries yet. Add income under the Income tab to track spending against it.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textHint.withValues(alpha: 0.95),
                  height: 1.35,
                ),
              )
            else
              InputDecorator(
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: AppColors.outline.withValues(alpha: 0.6),
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String?>(
                    isExpanded: true,
                    value: _selectedIncomeId,
                    hint: const Text('None'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Don’t subtract from income'),
                      ),
                      ..._incomes.map(
                        (inc) => DropdownMenuItem<String?>(
                          value: inc.id,
                          child: Text(
                            '${inc.name} · ${inc.amount}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => _selectedIncomeId = v),
                  ),
                ),
              ),
            if (!_loadingIncomes &&
                _incomes.isNotEmpty &&
                (_selectedIncomeId ?? '').trim().isNotEmpty) ...[
              const Gap(8),
              Text(
                'Subtract ${_expenseTotalForIncomeLink(receipt)} from the selected income (receipt total).',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary.withValues(alpha: 0.95),
                  height: 1.35,
                ),
              ),
            ],

            const Gap(16),
            ElevatedButton.icon(
              onPressed: _onSave,
              icon: const Icon(Icons.cloud_upload_outlined, size: 20),
              label: const Text('Save to expenses'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
              ),
            ),
            const Gap(10),
            OutlinedButton(
              onPressed: () {
                context.read<ScannerBloc>().add(const ScannerResetEvent());
                Navigator.of(context).pop();
              },
              child: const Text('Scan another receipt'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.receipt});
  final ScannedReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final hasSubtotal = receipt.subtotal.trim().isNotEmpty;
    final hasTax = receipt.tax.trim().isNotEmpty;
    final hasTotalAmount = receipt.totalAmount.trim().isNotEmpty;
    final hasAnyTotal = hasSubtotal || hasTax || hasTotalAmount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (receipt.currency.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Currency: ${receipt.currency}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          if (!hasAnyTotal)
            const Text(
              'Subtotal / tax not detected on this receipt.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            )
          else ...[
            if (hasTotalAmount) _totalRow('Total amount', receipt.totalAmount),
            if (hasTotalAmount && (hasSubtotal || hasTax)) const Gap(8),
            if (hasSubtotal) _totalRow('Subtotal', receipt.subtotal),
            if (hasSubtotal && hasTax) const Gap(6),
            if (hasTax) _totalRow('Tax', receipt.tax),
          ],
        ],
      ),
    );
  }

  Widget _totalRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
