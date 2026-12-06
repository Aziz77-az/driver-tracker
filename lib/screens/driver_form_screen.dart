import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/driver.dart';
import 'payment_fields.dart';

class DriverFormScreen extends StatefulWidget {
  final Driver? driver;

  const DriverFormScreen({super.key, this.driver});

  @override
  State<DriverFormScreen> createState() => _DriverFormScreenState();
}

class _DriverFormScreenState extends State<DriverFormScreen> {
  final _formKey = GlobalKey<FormState>();

  static const _fieldSeparator = ' / ';

  late final TextEditingController _identityController;
  late final TextEditingController _driverNumberController;
  late final TextEditingController _truckController;
  late final TextEditingController _stsController;

  late final TextEditingController _paidAmountController;
  late bool _isPaid;

  bool get _isEditing => widget.driver != null;

  @override
  void initState() {
    super.initState();
    final d = widget.driver;
    _identityController = TextEditingController(
      text: d == null ? '' : '${d.fullName}$_fieldSeparator${d.passport}',
    );
    _driverNumberController = TextEditingController(text: d?.driverNumber ?? '');
    _truckController = TextEditingController(
      text: d == null ? '' : '${d.truckPlate}$_fieldSeparator${d.truckModel}',
    );
    _stsController = TextEditingController(text: d?.sts ?? '');
    _paidAmountController = TextEditingController(
      text: d?.paymentAmount.replaceAll('.', ',') ?? '',
    );
    _isPaid = d?.isPaid ?? false;
  }

  @override
  void dispose() {
    _identityController.dispose();
    _driverNumberController.dispose();
    _truckController.dispose();
    _stsController.dispose();
    _paidAmountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final (fullName, passport) = _parseIdentity(_identityController.text)!;
    final (truckPlate, truckModel) = _parseTruck(_truckController.text)!;
    final sts = _stsController.text.trim();
    final now = DateTime.now().toIso8601String();

    if (_isEditing) {
      final amount = PaymentFields.savedAmount(_paidAmountController);
      final updated = widget.driver!.copyWith(
        fullName: fullName,
        driverNumber: _driverNumberController.text.trim(),
        passport: passport,
        truckPlate: truckPlate,
        truckModel: truckModel,
        sts: sts,
        paidAmount: _isPaid ? amount : '',
        dueAmount: _isPaid ? '' : amount,
        updatedAt: now,
      );
      await DatabaseHelper.instance.updateDriver(updated);
    } else {
      final newDriver = Driver(
        fullName: fullName,
        driverNumber: _driverNumberController.text.trim(),
        passport: passport,
        truckPlate: truckPlate,
        truckModel: truckModel,
        sts: sts,
        status: 'idle',
        updatedAt: now,
      );
      await DatabaseHelper.instance.insertDriver(newDriver);
    }

    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить водителя?'),
        content: Text('Это удалит запись «${widget.driver!.fullName}» без возможности восстановления.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Отмена')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await DatabaseHelper.instance.deleteDriver(widget.driver!.id!);
      if (mounted) Navigator.of(context).pop(true);
    }
  }

  (String, String)? _parseIdentity(String value) {
    final existing = widget.driver;
    return _parsePair(
      value,
      existing == null ? null : (existing.fullName, existing.passport),
    );
  }

  (String, String)? _parseTruck(String value) {
    final existing = widget.driver;
    return _parsePair(
      value,
      existing == null ? null : (existing.truckPlate, existing.truckModel),
    );
  }

  (String, String)? _parsePair(String value, (String, String)? existing) {
    if (existing case (final first, final second)) {
      if (value == '$first$_fieldSeparator$second') return existing;
    }

    final separator = value.indexOf('/');
    if (separator == -1) return null;

    final first = value.substring(0, separator).trim();
    final second = value.substring(separator + 1).trim();
    if (first.isEmpty || second.isEmpty) return null;
    return (first, second);
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Обязательное поле';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Редактировать водителя' : 'Новый водитель'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
              tooltip: 'Удалить',
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _identityController,
              decoration: const InputDecoration(
                labelText: 'ФИО и паспорт',
                hintText: 'Иван Иванов / 0000 000000',
                helperText: 'Разделите ФИО и паспорт знаком «/»',
                helperMaxLines: 2,
                errorMaxLines: 2,
                border: OutlineInputBorder(),
              ),
              validator: (value) => _parseIdentity(value ?? '') == null
                  ? 'Введите ФИО и паспорт через «/»'
                  : null,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _driverNumberController,
              decoration: const InputDecoration(labelText: 'Номер водителя', border: OutlineInputBorder()),
              validator: _requiredValidator,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _truckController,
              decoration: const InputDecoration(
                labelText: 'Госномер и модель фуры',
                hintText: 'А123ВС77 / Volvo FH',
                helperText: 'Разделите госномер и модель знаком «/»',
                helperMaxLines: 2,
                errorMaxLines: 2,
                border: OutlineInputBorder(),
              ),
              validator: (value) => _parseTruck(value ?? '') == null
                  ? 'Введите госномер и модель через «/»'
                  : null,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _stsController,
              decoration: const InputDecoration(
                labelText: 'СТС',
                hintText: 'Серия и номер',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 24),
            if (_isEditing) ...[
              PaymentFields(
                isPaid: _isPaid,
                amountController: _paidAmountController,
                onChanged: (isPaid) => setState(() => _isPaid = isPaid),
              ),
              const SizedBox(height: 24),
            ],
            FilledButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Сохранить изменения' : 'Добавить водителя'),
            ),
          ],
        ),
      ),
    );
  }
}
