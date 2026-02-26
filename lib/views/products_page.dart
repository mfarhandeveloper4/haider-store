import 'package:flutter/material.dart';
import 'package:haider_store/dialogs.dart';
import 'package:haider_store/model/product.dart';
import 'package:haider_store/providers/print_provider.dart';
import 'package:haider_store/providers/product_provider.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _isDownloadHovered = false;
  bool _isClearSelectionHovered = false;
  bool _isBulkPrintHovered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ProductProviderScope.of(context, listen: false).loadProducts();
    });
    _searchController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch(ProductProvider provider) {
    _searchController.clear();
    provider.filterProducts('');
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = ProductProviderScope.of(context);
    final printProvider = PrintProviderScope.of(context);
    final selectedPrintProducts = printProvider.selectedPrintProducts;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('All Products'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Search, browse, select multiple products and print in one run.',
                      style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          spacing: 10,
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                onChanged: productProvider.filterProducts,
                                decoration: InputDecoration(
                                  hintText: 'Search by name or barcode',
                                  prefixIcon: const Icon(Icons.search),
                                  suffixIcon: _searchController.text.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(Icons.clear),
                                          onPressed: () => _clearSearch(productProvider),
                                        )
                                      : null,
                                ),
                              ),
                            ),
                            MouseRegion(
                              cursor: SystemMouseCursors.click,
                              onEnter: (_) => setState(() => _isDownloadHovered = true),
                              onExit: (_) => setState(() => _isDownloadHovered = false),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                decoration: BoxDecoration(
                                  color:
                                      _isDownloadHovered
                                          ? const Color(0xFF1A1A1A)
                                          : Colors.black,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: IconButton(
                                  onPressed:
                                      () => printProvider.printProductsReport(
                                        productProvider.products,
                                      ),
                                  icon: const Icon(Icons.download),
                                  color: Colors.white,
                                  tooltip: 'Export PDF',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (selectedPrintProducts.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Selected Print List (${selectedPrintProducts.length})',
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                  ),
                                  MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    onEnter:
                                        (_) =>
                                            setState(() => _isClearSelectionHovered = true),
                                    onExit:
                                        (_) =>
                                            setState(() => _isClearSelectionHovered = false),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 160),
                                      decoration: BoxDecoration(
                                        color:
                                            _isClearSelectionHovered
                                                ? const Color(0xFFF0F0F0)
                                                : Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: TextButton(
                                        onPressed: printProvider.clearPrintSelection,
                                        child: const Text(
                                          'Clear Selection',
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    onEnter: (_) => setState(() => _isBulkPrintHovered = true),
                                    onExit: (_) => setState(() => _isBulkPrintHovered = false),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 160),
                                      decoration: BoxDecoration(
                                        color:
                                            _isBulkPrintHovered
                                                ? const Color(0xFF1A1A1A)
                                                : Colors.black,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: TextButton(
                                        onPressed: () async {
                                          final status =
                                              await printProvider.printSelectedProductsInOneTime();

                                          if (!mounted) {
                                            return;
                                          }

                                          switch (status) {
                                            case BulkPrintStatus.success:
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Selected products printed successfully',
                                                  ),
                                                ),
                                              );
                                              break;
                                            case BulkPrintStatus.emptySelection:
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text('No selected products to print'),
                                                ),
                                              );
                                              break;
                                            case BulkPrintStatus.failed:
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Failed to print selected products',
                                                  ),
                                                ),
                                              );
                                              break;
                                          }
                                        },
                                        child: const Text(
                                          'Print Selected',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxHeight: 180),
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: selectedPrintProducts.length,
                                  itemBuilder: (context, index) {
                                    final item = selectedPrintProducts[index];
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFAFAFA),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: const Color(0xFFEAEAEA),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.product.productName,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    'Barcode: ${item.product.barcode}',
                                                    style: const TextStyle(
                                                      color: Color(0xFF606060),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Text(
                                              'Copies: ${item.copies}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            TextButton(
                                              onPressed: () async {
                                                final copies =
                                                    await AppDialogs.askCopyCount(context);
                                                if (copies == null) {
                                                  return;
                                                }
                                                printProvider.addProductToPrintSelection(
                                                  item.product,
                                                  copies,
                                                );
                                              },
                                              child: const Text('Change'),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                printProvider.removeProductFromPrintSelection(
                                                  item.product.barcode,
                                                );
                                              },
                                              child: const Text('Remove'),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Expanded(
                      child:
                          productProvider.isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : productProvider.filteredProducts.isEmpty
                              ? const Center(child: Text('No products found.'))
                              : ListView.builder(
                                itemCount: productProvider.filteredProducts.length,
                                itemBuilder: (context, index) {
                                  final product = productProvider.filteredProducts[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _HoverProductCard(
                                      product: product,
                                      isSelected:
                                          printProvider.isProductInPrintSelection(product.barcode),
                                      selectedCopies: printProvider.selectedCopiesForProduct(
                                        product.barcode,
                                      ),
                                      onPrint: () async {
                                        await printProvider.printProduct(
                                          product,
                                          context,
                                          null,
                                        );
                                      },
                                      onEdit: () async {
                                        final updatedProduct =
                                            await AppDialogs.showEditProductDialog(
                                              context,
                                              product,
                                            );
                                        if (updatedProduct == null) {
                                          return;
                                        }

                                        final status = await productProvider.updateProduct(
                                          updatedProduct,
                                        );
                                        if (!mounted) {
                                          return;
                                        }

                                          switch (status) {
                                            case UpdateProductStatus.success:
                                              final selectedCopies = printProvider
                                                  .selectedCopiesForProduct(
                                                    updatedProduct.barcode,
                                                  );
                                              if (selectedCopies != null) {
                                                printProvider.addProductToPrintSelection(
                                                  updatedProduct,
                                                  selectedCopies,
                                                );
                                              }
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                  'Product updated successfully',
                                                ),
                                              ),
                                            );
                                            break;
                                          case UpdateProductStatus.notFound:
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Product not found for update',
                                                ),
                                              ),
                                            );
                                            break;
                                          case UpdateProductStatus.failed:
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text('Failed to update product'),
                                              ),
                                            );
                                            break;
                                        }
                                      },
                                      onDelete: () async {
                                        final confirmed =
                                            await AppDialogs.showDeleteProductDialog(
                                              context,
                                              product,
                                            );
                                        if (!confirmed) {
                                          return;
                                        }

                                        final status = await productProvider.deleteProduct(
                                          product.barcode,
                                        );
                                        if (!mounted) {
                                          return;
                                        }

                                        switch (status) {
                                          case DeleteProductStatus.success:
                                            printProvider.removeProductFromPrintSelection(
                                              product.barcode,
                                            );
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Product deleted successfully',
                                                ),
                                              ),
                                            );
                                            break;
                                          case DeleteProductStatus.notFound:
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text('Product not found for delete'),
                                              ),
                                            );
                                            break;
                                          case DeleteProductStatus.failed:
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text('Failed to delete product'),
                                              ),
                                            );
                                            break;
                                        }
                                      },
                                      onAddToSelection: () async {
                                        if (printProvider.isProductInPrintSelection(
                                          product.barcode,
                                        )) {
                                          printProvider.removeProductFromPrintSelection(
                                            product.barcode,
                                          );
                                          return;
                                        }

                                        final copies = await AppDialogs.askCopyCount(context);
                                        if (copies == null) {
                                          return;
                                        }

                                        printProvider.addProductToPrintSelection(
                                          product,
                                          copies,
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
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
}

class _HoverProductCard extends StatefulWidget {
  const _HoverProductCard({
    required this.product,
    required this.isSelected,
    required this.selectedCopies,
    required this.onPrint,
    required this.onEdit,
    required this.onDelete,
    required this.onAddToSelection,
  });

  final Product product;
  final bool isSelected;
  final int? selectedCopies;
  final Future<void> Function() onPrint;
  final Future<void> Function() onEdit;
  final Future<void> Function() onDelete;
  final Future<void> Function() onAddToSelection;

  @override
  State<_HoverProductCard> createState() => _HoverProductCardState();
}

class _HoverProductCardState extends State<_HoverProductCard> {
  bool _hovered = false;
  bool _printHovered = false;
  bool _editHovered = false;
  bool _deleteHovered = false;
  bool _selectHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _printHovered = false;
        _editHovered = false;
        _deleteHovered = false;
        _selectHovered = false;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _hovered ? const Color(0xFFF9F9F9) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color:
                widget.isSelected
                    ? const Color(0xFFCACACA)
                    : (_hovered ? const Color(0xFFE2E2E2) : const Color(0xFFECECEC)),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _hovered ? 0.08 : 0.03),
              blurRadius: _hovered ? 24 : 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.product.productName,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Barcode: ${widget.product.barcode}',
              style: const TextStyle(color: Color(0xFF4D4D4D), fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 2),
            Text(
              'Price: ${widget.product.price}',
              style: const TextStyle(color: Color(0xFF6B6B6B), fontWeight: FontWeight.w500),
            ),
            if (widget.isSelected && widget.selectedCopies != null) ...[
              const SizedBox(height: 6),
              Text(
                'Selected for bulk print: ${widget.selectedCopies} copies',
                style: const TextStyle(color: Color(0xFF3E3E3E), fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                _CardActionButton(
                  label: 'Print',
                  hovered: _printHovered,
                  onEnter: () => setState(() => _printHovered = true),
                  onExit: () => setState(() => _printHovered = false),
                  onTap: widget.onPrint,
                  dark: true,
                ),
                _CardActionButton(
                  label: 'Edit',
                  hovered: _editHovered,
                  onEnter: () => setState(() => _editHovered = true),
                  onExit: () => setState(() => _editHovered = false),
                  onTap: widget.onEdit,
                ),
                _CardActionButton(
                  label: 'Delete',
                  hovered: _deleteHovered,
                  onEnter: () => setState(() => _deleteHovered = true),
                  onExit: () => setState(() => _deleteHovered = false),
                  onTap: widget.onDelete,
                ),
                _CardActionButton(
                  label: widget.isSelected ? 'Remove Selection' : 'Add To Selection',
                  hovered: _selectHovered,
                  onEnter: () => setState(() => _selectHovered = true),
                  onExit: () => setState(() => _selectHovered = false),
                  onTap: widget.onAddToSelection,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardActionButton extends StatelessWidget {
  const _CardActionButton({
    required this.label,
    required this.hovered,
    required this.onEnter,
    required this.onExit,
    required this.onTap,
    this.dark = false,
  });

  final String label;
  final bool hovered;
  final VoidCallback onEnter;
  final VoidCallback onExit;
  final Future<void> Function() onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final background =
        dark
            ? (hovered ? const Color(0xFF1A1A1A) : Colors.black)
            : (hovered ? const Color(0xFFF0F0F0) : Colors.white);
    final textColor = dark ? Colors.white : Colors.black;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => onEnter(),
      onExit: (_) => onExit(),
      child: AnimatedScale(
        scale: hovered ? 1.06 : 1,
        duration: const Duration(milliseconds: 140),
        child: Material(
          color: background,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              await onTap();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(
                label,
                style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
