import 'package:flutter/material.dart';

class PaymentFields extends StatelessWidget {
  final bool? isPaid;
  final TextEditingController amountController;
  final ValueChanged<bool> onChanged;
  final bool showSelectionError;

  const PaymentFields({
    super.key,
    required this.isPaid,
    required this.amountController,
    required this.onChanged,
    this.showSelectionError = false,
  });

  static String savedAmount(TextEditingController controller) {
    return controller.text.trim().replaceAll(',', '.');
  }

  String? _validatePaidAmount(String? value) {
    final amount = value?.trim() ?? '';
    if (amount.isEmpty && isPaid != true) return null;
    if (!RegExp(r'^\d+([.,]\d{1,2})?$').hasMatch(amount) ||
        !RegExp(r'[1-9]').hasMatch(amount)) {
      return 'Введите сумму больше нуля, до двух знаков после запятой';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Оплата рейса', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        SegmentedButton<bool>(
          emptySelectionAllowed: isPaid == null,
          segments: const [
            ButtonSegment(value: false, label: Text('Не оплачено')),
            ButtonSegment(value: true, label: Text('Оплачено')),
          ],
          selected: {?isPaid},
          onSelectionChanged: (selection) => onChanged(selection.single),
        ),
        if (showSelectionError)
          Text(
            'Выберите статус оплаты',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        if (isPaid != null) ...[
          const SizedBox(height: 12),
          TextFormField(
            controller: amountController,
            decoration: InputDecoration(
              labelText: isPaid == true ? 'Сумма оплаты' : 'Сумма долга',
              helperText: isPaid == false ? 'Можно указать позже' : null,
              hintText: 'Например, 1500,50',
              border: const OutlineInputBorder(),
              errorMaxLines: 2,
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: _validatePaidAmount,
          ),
        ],
      ],
    );
  }
}
