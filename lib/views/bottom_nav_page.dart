import 'package:flutter/material.dart';
import 'package:haider_store/views/products_page.dart';

import 'barcode_entry_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  int _hoveredIndex = -1;

  final List<Widget> _pages = const [BarcodeEntryPage(), ProductsPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compactSidebar = constraints.maxWidth < 1000;

          return Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                width: compactSidebar ? 90 : 250,
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 24,
                      offset: const Offset(4, 0),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: compactSidebar
                              ? const Center(
                                  child: CircleAvatar(
                                    radius: 20,
                                    backgroundColor: Colors.black,
                                    child: Icon(Icons.storefront, color: Colors.white),
                                  ),
                                )
                              : const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Apple HT',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Barcode Manager',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF666666),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                        const SizedBox(height: 28),
                        _SidebarItem(
                          icon: Icons.add_box_rounded,
                          label: 'Add Product',
                          compact: compactSidebar,
                          selected: _currentIndex == 0,
                          hovered: _hoveredIndex == 0,
                          onHover: (hovering) {
                            setState(() {
                              _hoveredIndex = hovering ? 0 : -1;
                            });
                          },
                          onTap: () {
                            setState(() {
                              _currentIndex = 0;
                            });
                          },
                        ),
                        const SizedBox(height: 10),
                        _SidebarItem(
                          icon: Icons.store_mall_directory,
                          label: 'Store',
                          compact: compactSidebar,
                          selected: _currentIndex == 1,
                          hovered: _hoveredIndex == 1,
                          onHover: (hovering) {
                            setState(() {
                              _hoveredIndex = hovering ? 1 : -1;
                            });
                          },
                          onTap: () {
                            setState(() {
                              _currentIndex = 1;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: KeyedSubtree(
                        key: ValueKey(_currentIndex),
                        child: _pages[_currentIndex],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.hovered,
    required this.compact,
    required this.onTap,
    required this.onHover,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool hovered;
  final bool compact;
  final VoidCallback onTap;
  final ValueChanged<bool> onHover;

  @override
  Widget build(BuildContext context) {
    final activeColor = selected ? Colors.black : const Color(0xFF3A3A3A);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 0 : 14,
            vertical: compact ? 12 : 14,
          ),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFFEEEEEE)
                : hovered
                    ? const Color(0xFFF4F4F4)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: compact
              ? Center(child: Icon(icon, color: activeColor, size: 22))
              : Row(
                  children: [
                    Icon(icon, color: activeColor, size: 21),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        label,
                        style: TextStyle(
                          color: activeColor,
                          fontSize: 15,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
