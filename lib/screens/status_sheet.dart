import 'package:flutter/material.dart';

import 'payment_fields.dart';

class StatusResult {
  final String status;
  final String routeFrom;
  final String routeTo;
  final String? paidAmount;
  final String? dueAmount;

  const StatusResult({
    required this.status,
    required this.routeFrom,
    required this.routeTo,
    this.paidAmount,
    this.dueAmount,
  });
}

Future<StatusResult?> showStatusSheet(
  BuildContext context, {
  required String initialStatus,
  required String initialFrom,
  required String initialTo,
  required String initialPaymentAmount,
  required bool initialIsPaid,
}) {
  return showModalBottomSheet<StatusResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => _StatusSheetContent(
      initialStatus: initialStatus,
      initialFrom: initialFrom,
      initialTo: initialTo,
      initialPaymentAmount: initialPaymentAmount,
      initialIsPaid: initialIsPaid,
    ),
  );
}

class _StatusSheetContent extends StatefulWidget {
  final String initialStatus;
  final String initialFrom;
  final String initialTo;
  final String initialPaymentAmount;
  final bool initialIsPaid;

  const _StatusSheetContent({
    required this.initialStatus,
    required this.initialFrom,
    required this.initialTo,
    required this.initialPaymentAmount,
    required this.initialIsPaid,
  });

  @override
  State<_StatusSheetContent> createState() => _StatusSheetContentState();
}

class _StatusSheetContentState extends State<_StatusSheetContent> {
  final _formKey = GlobalKey<FormState>();
  late String _status;
  bool? _isPaid;
  bool _showPaymentError = false;
  late final TextEditingController _fromController;
  late final TextEditingController _toController;
  late final TextEditingController _paidAmountController;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    if (_status == 'enroute') {
      _isPaid = widget.initialIsPaid;
    }
    _fromController = TextEditingController(text: widget.initialFrom);
    _toController = TextEditingController(text: widget.initialTo);
    _paidAmountController = TextEditingController(
      text: _status == 'enroute'
          ? widget.initialPaymentAmount.replaceAll('.', ',')
          : '',
    );
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _paidAmountController.dispose();
    super.dispose();
  }

  void _save() {
    final enroute = _status == 'enroute';
    if (enroute && _isPaid == null) {
      setState(() => _showPaymentError = true);
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final amount = PaymentFields.savedAmount(_paidAmountController);
    Navigator.of(context).pop(
      StatusResult(
        status: _status,
        routeFrom: enroute ? _fromController.text.trim() : '',
        routeTo: enroute ? _toController.text.trim() : '',
        paidAmount: enroute ? (_isPaid == true ? amount : '') : null,
        dueAmount: enroute ? (_isPaid == false ? amount : '') : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom +
            20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Статус водителя', style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'idle', label: Text('Простой')),
                ButtonSegment(value: 'enroute', label: Text('В пути')),
              ],
              selected: {_status},
              onSelectionChanged: (selection) {
                setState(() => _status = selection.single);
              },
            ),
            if (_status == 'enroute') ...[
              const SizedBox(height: 16),
              TextField(
                controller: _fromController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Откуда',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _toController,
                decoration: const InputDecoration(
                  labelText: 'Куда',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              PaymentFields(
                isPaid: _isPaid,
                amountController: _paidAmountController,
                showSelectionError: _showPaymentError,
                onChanged: (isPaid) {
                  setState(() {
                    _isPaid = isPaid;
                    _showPaymentError = false;
                  });
                },
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Сохранить')),
          ],
        ),
      ),
    );
  }
}
