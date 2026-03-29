import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/mart.dart';
import '../../../../domain/entities/scanned_receipt.dart';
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
  bool _loadingMarts = true;
  String? _selectedMartId;

  @override
  void initState() {
    super.initState();
    _loadMarts();
  }

  Future<void> _loadMarts() async {
    final result = await sl<GetMartsUseCase>().call();
    if (!mounted) return;
    setState(() {
      _loadingMarts = false;
      _marts = result.fold((_) => <Mart>[], (list) => list);
    });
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
    final toSave = widget.receipt.copyWith(
      martId: id ?? '',
      martName: selectedMart?.name ?? '',
    );
    bloc.add(ScannerSaveExpenseEvent(toSave));
  }

  @override
  Widget build(BuildContext context) {
    final receipt = widget.receipt;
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
                    ],
                  ),
                ),
              ],
            ),
            const Gap(20),

            if (receipt.warnings.isNotEmpty) ...[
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
                        receipt.warnings.join('\n'),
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
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                ),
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
                    borderSide: BorderSide(color: AppColors.outline.withValues(alpha: 0.6)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
    final hasAnyTotal = hasSubtotal || hasTax;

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
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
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
