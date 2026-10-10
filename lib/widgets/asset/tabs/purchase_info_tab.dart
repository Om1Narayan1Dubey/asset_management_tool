import 'package:flutter/material.dart';
import '../../../modules/asset_model.dart';

class PurchaseInfoTab extends StatefulWidget {
  final AssetMaster? existingAsset;
  const PurchaseInfoTab({super.key, this.existingAsset});

  @override
  State<PurchaseInfoTab> createState() => PurchaseInfoTabState();
}

class PurchaseInfoTabState extends State<PurchaseInfoTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _vendorController = TextEditingController();
  final _orderController = TextEditingController();
  final _costController = TextEditingController();
  DateTime? _purchaseDate;

  @override
  void initState() {
    super.initState();

    if (widget.existingAsset != null) {
      final e = widget.existingAsset!;
      _vendorController.text = e.vendor;
      _orderController.text = e.orderNumber;
      _costController.text = e.purchaseCost > 0 ? e.purchaseCost.toString() : '';
      _purchaseDate = e.purchaseDate;
    }
  }
  @override
  void dispose() {
    _vendorController.dispose();
    _orderController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Map<String, dynamic> getPurchaseInfoData() {
    return {
      'vendor': _vendorController.text.trim(),
      'orderNumber': _orderController.text.trim(),
      'purchaseCost': double.tryParse(_costController.text.trim()) ?? 0.0,
      'purchaseDate': _purchaseDate,
    };
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _purchaseDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Financial Details',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _vendorController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Vendor / Supplier Name',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white54),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _orderController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Order / Invoice Number',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white54),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _costController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Purchase Cost (₹)',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white54),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
              ),
              prefixText: '₹ ',
              prefixStyle: TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'Warranty & Timeline',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white54),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _purchaseDate == null
                        ? 'Select Purchase Date'
                        : 'Purchased on: ${_purchaseDate!.day}/${_purchaseDate!.month}/${_purchaseDate!.year}',
                    style: TextStyle(
                      color: _purchaseDate == null
                          ? Colors.white70
                          : Colors.white,
                      fontSize: 16,
                    ),
                  ),
                  const Icon(Icons.calendar_today, color: Colors.white70),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
