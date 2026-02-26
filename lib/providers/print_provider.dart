import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:haider_store/model/product.dart';
import 'package:haider_store/utils/utils.dart';

enum BulkPrintStatus { success, emptySelection, failed }

class SelectedPrintProduct {
  const SelectedPrintProduct({required this.product, required this.copies});

  final Product product;
  final int copies;
}

class PrintProvider extends ChangeNotifier {
  final Map<String, SelectedPrintProduct> _selectedPrintProducts =
      <String, SelectedPrintProduct>{};

  bool _isBulkPrinting = false;

  bool get isBulkPrinting => _isBulkPrinting;
  List<SelectedPrintProduct> get selectedPrintProducts =>
      List<SelectedPrintProduct>.unmodifiable(_selectedPrintProducts.values);

  bool isProductInPrintSelection(String barcode) {
    return _selectedPrintProducts.containsKey(barcode);
  }

  int? selectedCopiesForProduct(String barcode) {
    return _selectedPrintProducts[barcode]?.copies;
  }

  void addProductToPrintSelection(Product product, int copies) {
    _selectedPrintProducts[product.barcode] =
        SelectedPrintProduct(product: product, copies: copies);
    notifyListeners();
  }

  void removeProductFromPrintSelection(String barcode) {
    _selectedPrintProducts.remove(barcode);
    notifyListeners();
  }

  void clearPrintSelection() {
    _selectedPrintProducts.clear();
    notifyListeners();
  }

  Future<void> printProduct(
    Product product,
    BuildContext context,
    Uint8List? logoBytes,
  ) async {
    await generateAndPrint(product, logoBytes, context);
  }

  Future<void> printProductsReport(List<Product> products) async {
    await generatePdfWeb(products);
  }

  Future<BulkPrintStatus> printSelectedProductsInOneTime() async {
    if (_isBulkPrinting) {
      return BulkPrintStatus.failed;
    }

    if (_selectedPrintProducts.isEmpty) {
      return BulkPrintStatus.emptySelection;
    }

    _isBulkPrinting = true;
    notifyListeners();

    try {
      final items =
          _selectedPrintProducts.values
              .map(
                (entry) =>
                    BulkPrintProduct(product: entry.product, copies: entry.copies),
              )
              .toList();

      if (items.isEmpty) {
        return BulkPrintStatus.emptySelection;
      }

      await generateAndPrintBulk(items);
      _selectedPrintProducts.clear();
      notifyListeners();
      return BulkPrintStatus.success;
    } catch (_) {
      return BulkPrintStatus.failed;
    } finally {
      _isBulkPrinting = false;
      notifyListeners();
    }
  }
}

class PrintProviderScope extends InheritedNotifier<PrintProvider> {
  const PrintProviderScope({
    super.key,
    required PrintProvider notifier,
    required super.child,
  }) : super(notifier: notifier);

  static PrintProvider of(BuildContext context, {bool listen = true}) {
    if (listen) {
      final scope = context.dependOnInheritedWidgetOfExactType<PrintProviderScope>();
      if (scope?.notifier == null) {
        throw FlutterError('PrintProviderScope not found in widget tree.');
      }
      return scope!.notifier!;
    }

    final element = context.getElementForInheritedWidgetOfExactType<PrintProviderScope>();
    final widget = element?.widget as PrintProviderScope?;
    if (widget?.notifier == null) {
      throw FlutterError('PrintProviderScope not found in widget tree.');
    }

    return widget!.notifier!;
  }
}
