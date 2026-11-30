import 'package:core/api/api.dart';
import 'package:flutter/material.dart';

import '../di/pos_composition.dart';

class ShiftCashMovementScreen extends StatefulWidget {
  const ShiftCashMovementScreen({super.key, required this.composition});

  final PosComposition composition;

  @override
  State<ShiftCashMovementScreen> createState() =>
      _ShiftCashMovementScreenState();
}

class _ShiftCashMovementScreenState extends State<ShiftCashMovementScreen> {
  OpenShiftStatusResponse? _openShift;
  List<ShiftCashMovementResponse> _items = [];
  bool _loading = true;
  String? _error;
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String _kind = 'INGRESO';
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final storeId = widget.composition.requireStoreId;
    final open = await widget.composition.shiftService.getOpenShift(storeId);
    switch (open) {
      case ApiSuccess<OpenShiftStatusResponse>(data: final shift):
        final list = await widget.composition.shiftService.listCashMovements(
          storeId,
          shift.shiftId,
        );
        if (!mounted) return;
        switch (list) {
          case ApiSuccess<ListShiftCashMovementsResponse>(data: final data):
            setState(() {
              _openShift = shift;
              _items = data.items;
              _loading = false;
            });
          case ApiFailure<ListShiftCashMovementsResponse>(error: final e):
            setState(() {
              _error = e.message;
              _loading = false;
            });
        }
      case ApiFailure<OpenShiftStatusResponse>(error: final e):
        setState(() {
          _error = e.message;
          _loading = false;
        });
    }
  }

  Future<void> _submit() async {
    final shift = _openShift;
    if (shift == null) return;
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingrese un monto válido en pesos.')),
      );
      return;
    }
    setState(() => _submitting = true);
    final result = await widget.composition.shiftService.recordCashMovement(
      widget.composition.requireStoreId,
      shift.shiftId,
      RecordShiftCashMovementRequest(
        kind: _kind,
        amountClp: amount,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    switch (result) {
      case ApiSuccess<ShiftCashMovementResponse>():
        _amountController.clear();
        _noteController.clear();
        await _reload();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            key: Key('shift_cash_success_snackbar'),
            content: Text('Movimiento registrado.'),
          ),
        );
      case ApiFailure<ShiftCashMovementResponse>(error: final e):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Movimientos de caja')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'INGRESO',
                            label: Text('Ingreso'),
                          ),
                          ButtonSegment(
                            value: 'RETIRO',
                            label: Text('Retiro'),
                          ),
                        ],
                        selected: {_kind},
                        onSelectionChanged: (s) =>
                            setState(() => _kind = s.first),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('shift_cash_amount_field'),
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Monto (CLP)',
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        key: const Key('shift_cash_note_field'),
                        controller: _noteController,
                        decoration: const InputDecoration(
                          labelText: 'Nota (opcional)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        key: const Key('shift_cash_submit_button'),
                        onPressed: _submitting ? null : _submit,
                        child: _submitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Registrar'),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Movimientos del turno',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.builder(
                          key: const Key('shift_cash_movement_list'),
                          itemCount: _items.length,
                          itemBuilder: (context, index) {
                            final m = _items[index];
                            final sign =
                                m.kind == 'RETIRO' ? '−' : '+';
                            return ListTile(
                              title: Text('$sign\$${m.amountClp}'),
                              subtitle: Text(
                                '${m.kind}${m.note != null ? ' — ${m.note}' : ''}',
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}