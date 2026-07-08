import 'package:flutter/material.dart';

class AddLedgerDialog extends StatefulWidget {
  final Function(String tenant, String property, double amount, String status) onAdd;

  const AddLedgerDialog({
    super.key,
    required this.onAdd,
  });

  @override
  State<AddLedgerDialog> createState() => _AddLedgerDialogState();
}

class _AddLedgerDialogState extends State<AddLedgerDialog> {
  final _tenantController = TextEditingController();
  final _propertyController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedStatus = 'Paid';

  @override
  void dispose() {
    _tenantController.dispose();
    _propertyController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: const Text(
        'Log Rent Payment',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _tenantController,
              decoration: const InputDecoration(
                labelText: 'Tenant Name',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _propertyController,
              decoration: const InputDecoration(
                labelText: 'Property Details',
                prefixIcon: Icon(Icons.home),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Rent Amount',
                prefixIcon: Icon(Icons.attach_money),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
              items: ['Paid', 'Pending', 'Overdue'].map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(status),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedStatus = val;
                  });
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () {
            final tenant = _tenantController.text;
            final property = _propertyController.text;
            final amount = double.tryParse(_amountController.text) ?? 0.0;
            if (tenant.isNotEmpty && property.isNotEmpty && amount > 0) {
              widget.onAdd(tenant, property, amount, _selectedStatus);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Payment ledger logged successfully!'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
          child: const Text('Log Payment'),
        ),
      ],
    );
  }
}
