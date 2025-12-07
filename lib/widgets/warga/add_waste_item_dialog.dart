import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/waste_type_model.dart';
import '../../utils/formatters.dart';

class AddWasteItemDialog extends StatefulWidget {
  final List<WasteTypeModel> wasteTypes;
  final Function(WasteItem) onAdd;

  const AddWasteItemDialog({
    super.key,
    required this.wasteTypes,
    required this.onAdd,
  });

  static void show(
    BuildContext context,
    List<WasteTypeModel> wasteTypes,
    Function(WasteItem) onAdd,
  ) {
    showDialog(
      context: context,
      builder: (context) => AddWasteItemDialog(
        wasteTypes: wasteTypes,
        onAdd: onAdd,
      ),
    );
  }

  @override
  State<AddWasteItemDialog> createState() => _AddWasteItemDialogState();
}

class _AddWasteItemDialogState extends State<AddWasteItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  WasteTypeModel? _selectedWasteType;

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Jenis Sampah'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Jenis Sampah'),
              const SizedBox(height: 8),
              DropdownButtonFormField<WasteTypeModel>(
                value: _selectedWasteType,
                decoration: const InputDecoration(
                  hintText: 'Pilih jenis sampah',
                ),
                items: widget.wasteTypes.map((wasteType) {
                  return DropdownMenuItem(
                    value: wasteType,
                    child: Text(wasteType.name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedWasteType = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Pilih jenis sampah';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text('Berat Estimasi (kg)'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _weightController,
                decoration: const InputDecoration(
                  hintText: 'Contoh: 2.5',
                  suffixText: 'kg',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r'^\d+\.?\d{0,2}'),
                  ),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Masukkan berat';
                  }
                  final weight = double.tryParse(value);
                  if (weight == null || weight <= 0) {
                    return 'Berat harus lebih dari 0';
                  }
                  return null;
                },
              ),
              if (_selectedWasteType != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Harga: ${Formatters.formatCurrency(_selectedWasteType!.pricePerKg.toInt())}/kg',
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _handleSubmit,
          child: const Text('Tambah'),
        ),
      ],
    );
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      final weight = double.parse(_weightController.text);
      final item = WasteItem(
        wasteTypeId: _selectedWasteType!.id,
        wasteTypeName: _selectedWasteType!.name,
        estimatedWeight: weight,
        pricePerKg: _selectedWasteType!.pricePerKg,
      );

      Navigator.pop(context);
      widget.onAdd(item);
    }
  }
}