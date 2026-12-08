import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../services/advisory_repository.dart';
import '../services/tax_calculator_service.dart';
import '../theme/app_theme.dart';
import '../widgets/contact_sheet.dart';

class TaxCalculatorScreen extends StatefulWidget {
  const TaxCalculatorScreen({
    super.key,
    required this.repository,
  });

  final AdvisoryRepository repository;

  @override
  State<TaxCalculatorScreen> createState() => _TaxCalculatorScreenState();
}

class _TaxCalculatorScreenState extends State<TaxCalculatorScreen> {
  TaxCategory _category = TaxCategory.salaried;
  bool _isMonthly = true;
  final TextEditingController _incomeCtrl =
      TextEditingController(text: '250000');
  final NumberFormat _pkrFormat = NumberFormat('#,##0', 'en_US');

  @override
  void dispose() {
    _incomeCtrl.dispose();
    super.dispose();
  }

  double get _parsedIncome {
    final cleaned = _incomeCtrl.text.replaceAll(',', '').trim();
    return double.tryParse(cleaned) ?? 0.0;
  }

  String _formatRs(double amount) => 'Rs. ${_pkrFormat.format(amount.round())}';

  @override
  Widget build(BuildContext context) {
    final result = TaxCalculatorService.calculate(
      category: _category,
      incomeAmount: _parsedIncome,
      isMonthlyInput: _isMonthly,
    );

    final advisor = widget.repository.ceo ??
        (widget.repository.consultants.isNotEmpty
            ? widget.repository.consultants.first
            : null);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1060),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color:
                                AppTheme.emeraldAccent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.calculate_rounded,
                            color: AppTheme.emeraldAccent,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Pakistan FBR Income Tax Calculator',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Tax Year 2025–26 Slabs (Salaried, Business/AOP & Section 154A IT Exports)',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      '1. Select Taxpayer Category',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: TaxCategory.values.map((cat) {
                        final selected = cat == _category;
                        return ChoiceChip(
                          label: Text(cat.title),
                          selected: selected,
                          selectedColor: AppTheme.navyPrimary,
                          labelStyle: TextStyle(
                            color:
                                selected ? Colors.white : AppTheme.textPrimary,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.normal,
                          ),
                          onSelected: (_) => setState(() => _category = cat),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _category.subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            '2. Enter Taxable Income (PKR)',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: true, label: Text('Monthly')),
                            ButtonSegment(value: false, label: Text('Annual')),
                          ],
                          selected: {_isMonthly},
                          onSelectionChanged: (s) {
                            final nextMonthly = s.first;
                            if (nextMonthly == _isMonthly) return;
                            final currentVal = _parsedIncome;
                            final converted = nextMonthly
                                ? (currentVal / 12).round()
                                : (currentVal * 12).round();
                            setState(() {
                              _isMonthly = nextMonthly;
                              _incomeCtrl.text =
                                  converted > 0 ? '$converted' : '';
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _incomeCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9,]')),
                      ],
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.navyPrimary,
                      ),
                      decoration: InputDecoration(
                        prefixText: 'PKR ',
                        labelText: _isMonthly
                            ? 'Monthly Income'
                            : 'Annual Taxable Income',
                        suffixIcon: IconButton(
                          tooltip: 'Clear',
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _incomeCtrl.clear();
                            setState(() {});
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _QuickAmountChip(
                          label: _isMonthly ? '100,000' : '1,200,000',
                          onTap: () {
                            _incomeCtrl.text =
                                _isMonthly ? '100000' : '1200000';
                            setState(() {});
                          },
                        ),
                        _QuickAmountChip(
                          label: _isMonthly ? '250,000' : '3,000,000',
                          onTap: () {
                            _incomeCtrl.text =
                                _isMonthly ? '250000' : '3000000';
                            setState(() {});
                          },
                        ),
                        _QuickAmountChip(
                          label: _isMonthly ? '500,000' : '6,000,000',
                          onTap: () {
                            _incomeCtrl.text =
                                _isMonthly ? '500000' : '6000000';
                            setState(() {});
                          },
                        ),
                        _QuickAmountChip(
                          label: _isMonthly ? '1,000,000' : '12,000,000',
                          onTap: () {
                            _incomeCtrl.text =
                                _isMonthly ? '1000000' : '12000000';
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.navyDark, AppTheme.navyPrimary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Calculated Tax Summary',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Effective Rate: ${result.effectiveRatePercent.toStringAsFixed(2)}%',
                          style: const TextStyle(
                            color: Color(0xFF7BE3C4),
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 620;
                      final cards = [
                        _ResultTile(
                          label: 'Monthly Tax',
                          value: _formatRs(result.totalMonthlyTax),
                          highlight: true,
                        ),
                        _ResultTile(
                          label: 'Annual Tax',
                          value: _formatRs(result.totalAnnualTax),
                          highlight: true,
                        ),
                        _ResultTile(
                          label: 'Net Monthly Income',
                          value: _formatRs(result.netMonthlyIncome),
                        ),
                        _ResultTile(
                          label: 'Net Annual Income',
                          value: _formatRs(result.netAnnualIncome),
                        ),
                      ];

                      if (isWide) {
                        return Row(
                          children: cards
                              .map(
                                (c) => Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 10),
                                    child: c,
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      }
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: cards
                            .map(
                              (c) => SizedBox(
                                width: (constraints.maxWidth - 10) / 2,
                                child: c,
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Applied Rule: ${result.appliedSlabDescription}',
                    style: const TextStyle(
                      color: Color(0xFFD6E2F0),
                      fontSize: 13,
                    ),
                  ),
                  if (result.surchargeAnnualTax > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Includes High-Income Surcharge (> Rs. 10M): ${_formatRs(result.surchargeAnnualTax)} / year',
                      style: const TextStyle(
                        color: Color(0xFFF3D283),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (advisor != null) ...[
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () {
                        final msg =
                            'Calculated FBR Tax (${_category.title}):\n'
                            'Annual Income: ${_formatRs(result.annualIncome)}\n'
                            'Annual Tax: ${_formatRs(result.totalAnnualTax)} '
                            '(${_formatRs(result.totalMonthlyTax)}/month)\n'
                            'Please help me with tax filing / optimization.';
                        showConsultantContactSheet(
                          context: context,
                          consultant: advisor,
                          repository: widget.repository,
                          prefilledTopic: 'Tax Filing (${_category.title})',
                          prefilledMessage: msg,
                        );
                      },
                      icon: const Icon(Icons.support_agent_rounded),
                      label: Text(
                        'Consult ${advisor.name} About This Calculation',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Applicable FBR Tax Slabs (FY 2025–26)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(result.slabs.length, (index) {
                      final slab = result.slabs[index];
                      final isActive = index == result.activeSlabIndex;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppTheme.emeraldAccent.withValues(alpha: 0.1)
                              : AppTheme.surfaceBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isActive
                                ? AppTheme.emeraldAccent
                                : AppTheme.borderSubtle,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isActive
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                              size: 18,
                              color: isActive
                                  ? AppTheme.emeraldAccent
                                  : AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                slab.label,
                                style: TextStyle(
                                  fontWeight: isActive
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: AppTheme.textPrimary,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 6),
                    const Text(
                      'Note: Standard FBR Finance Act 2025–26 rates shown for quick estimation. Final liability may vary with tax credits, rebates (e.g. full-time teacher/researcher), or withholding adjustments.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAmountChip extends StatelessWidget {
  const _QuickAmountChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text('Rs. $label'),
      onPressed: onTap,
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: highlight ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFC5D5E8),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: highlight ? const Color(0xFF7BE3C4) : Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
        ],
      ),
    );
  }
}
