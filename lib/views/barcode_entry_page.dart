import 'dart:typed_data';

import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:haider_store/model/product.dart';
import 'package:haider_store/providers/print_provider.dart';
import 'package:haider_store/providers/product_provider.dart';

class BarcodeEntryPage extends StatefulWidget {
  const BarcodeEntryPage({super.key});

  @override
  State<BarcodeEntryPage> createState() => _BarcodeEntryPageState();
}

class _BarcodeEntryPageState extends State<BarcodeEntryPage> {
  final _formKey = GlobalKey<FormState>();
  int _copies = 1;
  BarcodeType _selectedBarcodeType = BarcodeType.Code128;

  final TextEditingController storeNameController = TextEditingController(
    text: 'APPLE HT ACCESSORY',
  );
  final TextEditingController productNameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController barcodeController = TextEditingController(text: 'H');

  final Map<BarcodeType, Barcode> _barcodeTypeMap = {
    BarcodeType.Code128: Barcode.code128(),
    BarcodeType.Code39: Barcode.code39(),
  };

  Uint8List? imageBytes;

  @override
  void initState() {
    super.initState();
    _loadImage();
    productNameController.addListener(_refreshPreview);
    priceController.addListener(_refreshPreview);
    barcodeController.addListener(_refreshPreview);
    storeNameController.addListener(_refreshPreview);
  }

  @override
  void dispose() {
    storeNameController.removeListener(_refreshPreview);
    productNameController.removeListener(_refreshPreview);
    priceController.removeListener(_refreshPreview);
    barcodeController.removeListener(_refreshPreview);
    storeNameController.dispose();
    productNameController.dispose();
    priceController.dispose();
    barcodeController.dispose();
    super.dispose();
  }

  void _refreshPreview() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _loadImage() async {
    imageBytes =
        (await rootBundle.load('assets/apple_logo.png')).buffer.asUint8List();
  }

  Product _buildProduct() {
    return Product(
      storeName: storeNameController.text,
      productName: productNameController.text,
      price: priceController.text,
      barcode: barcodeController.text,
      copyLength: _copies,
    );
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = ProductProviderScope.of(context);
    final printProvider = PrintProviderScope.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 980;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Create Label', style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    const Text(
                      'Enter product details, preview instantly, then save or print.',
                      style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
                    ),
                    const SizedBox(height: 18),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 14,
                                runSpacing: 14,
                                children: [
                                  SizedBox(
                                    width: isWide ? 510 : constraints.maxWidth - 76,
                                    child: TextFormField(
                                      decoration: const InputDecoration(labelText: 'Store Name'),
                                      controller: storeNameController,
                                      validator: (value) => value!.isEmpty ? 'Required' : null,
                                    ),
                                  ),
                                  SizedBox(
                                    width: isWide ? 510 : constraints.maxWidth - 76,
                                    child: TextFormField(
                                      decoration:
                                          const InputDecoration(labelText: 'Product Name'),
                                      controller: productNameController,
                                      validator: (value) => value!.isEmpty ? 'Required' : null,
                                    ),
                                  ),
                                  SizedBox(
                                    width: isWide ? 510 : constraints.maxWidth - 76,
                                    child: TextFormField(
                                      decoration: const InputDecoration(labelText: 'Price'),
                                      keyboardType: TextInputType.number,
                                      controller: priceController,
                                      validator: (value) => value!.isEmpty ? 'Required' : null,
                                    ),
                                  ),
                                  SizedBox(
                                    width: isWide ? 510 : constraints.maxWidth - 76,
                                    child: TextFormField(
                                      decoration: const InputDecoration(labelText: 'Barcode'),
                                      controller: barcodeController,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Required';
                                        }
                                        if (value.length < 5) {
                                          return 'Minimum 5 characters required';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  _HoverActionButton(
                                    label: 'Print',
                                    onPressed: () async {
                                      if (!_formKey.currentState!.validate()) {
                                        return;
                                      }
                                      await printProvider.printProduct(
                                        _buildProduct(),
                                        context,
                                        imageBytes,
                                      );
                                    },
                                  ),
                                  _HoverActionButton(
                                    label: 'Preview',
                                    isSecondary: true,
                                    onPressed: () => setState(() {}),
                                  ),
                                  _HoverActionButton(
                                    label: productProvider.isSaving ? 'Saving...' : 'Save',
                                    onPressed: () async {
                                      if (!_formKey.currentState!.validate() ||
                                          productProvider.isSaving) {
                                        return;
                                      }

                                      final status = await productProvider.saveProduct(
                                        _buildProduct(),
                                      );

                                      if (!mounted) {
                                        return;
                                      }

                                      switch (status) {
                                        case SaveProductStatus.success:
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Product added successfully'),
                                            ),
                                          );
                                          productNameController.clear();
                                          priceController.clear();
                                          break;
                                        case SaveProductStatus.alreadyExists:
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Product already exists with barcode: ${barcodeController.text}',
                                              ),
                                            ),
                                          );
                                          break;
                                        case SaveProductStatus.failed:
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Failed to add product'),
                                            ),
                                          );
                                          break;
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: barcodeController.text.isNotEmpty
                          ? Card(
                              key: ValueKey(barcodeController.text),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Live Preview',
                                      style: Theme.of(context).textTheme.titleLarge,
                                    ),
                                    const SizedBox(height: 14),
                                    Center(child: _buildLabelPreview()),
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLabelPreview() {
    return Container(
      width: 240,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black.withValues(alpha: 0.22)),
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          spacing: 4,
          children: [
            Text(
              storeNameController.text.toUpperCase(),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              productNameController.text,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                decoration: TextDecoration.underline,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
            BarcodeWidget(
              barcode: _barcodeTypeMap[_selectedBarcodeType]!,
              data: barcodeController.text,
              width: 220,
              height: 70,
              drawText: false,
              color: Colors.black,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  barcodeController.text,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                Row(
                  children: [
                    const Text(
                      'Rs :',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      '${priceController.text}/-',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HoverActionButton extends StatefulWidget {
  const _HoverActionButton({
    required this.label,
    required this.onPressed,
    this.isSecondary = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isSecondary;

  @override
  State<_HoverActionButton> createState() => _HoverActionButtonState();
}

class _HoverActionButtonState extends State<_HoverActionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final background = widget.isSecondary
        ? (_hovered ? const Color(0xFFF0F0F0) : Colors.white)
        : (_hovered ? const Color(0xFF1B1B1B) : Colors.black);
    final foreground = widget.isSecondary ? Colors.black : Colors.white;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.02 : 1,
        duration: const Duration(milliseconds: 140),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _hovered ? 0.14 : 0.08),
                blurRadius: _hovered ? 16 : 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: widget.onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: background,
              foregroundColor: foreground,
              side: widget.isSecondary
                  ? const BorderSide(color: Color(0xFFD9D9D9))
                  : BorderSide.none,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(widget.label),
            ),
          ),
        ),
      ),
    );
  }
}
