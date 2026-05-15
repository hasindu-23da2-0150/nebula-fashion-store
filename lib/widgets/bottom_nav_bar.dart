import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/theme_constants.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  const BottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              index: 0,
              isSelected: currentIndex == 0,
              icon: Icons.home_outlined,
              label: 'Home',
            ),
            _NavItem(
              index: 1,
              isSelected: currentIndex == 1,
              icon: Icons.shopping_bag_outlined,
              label: 'Cart',
            ),
            _NavItem(
              index: 2,
              isSelected: currentIndex == 2,
              icon: Icons.history,
              label: 'Orders',
            ),
            _NavItem(
              index: 3,
              isSelected: currentIndex == 3,
              icon: Icons.person_outline,
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final int index;
  final bool isSelected;
  final IconData icon;
  final String label;
  const _NavItem({
    required this.index,
    required this.isSelected,
    required this.icon,
    required this.label,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.isSelected
        ? AppTheme.primaryColor
        : _isHovered
        ? AppTheme.primaryColor.withOpacity(0.8)
        : Colors.grey;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () {
          switch (widget.index) {
            case 0:
              Navigator.pushNamed(context, '/home');
              break;
            case 1:
              Navigator.pushNamed(context, '/cart');
              break;
            case 2:
              Navigator.pushNamed(context, '/order-history');
              break;
            case 3:
              Navigator.pushNamed(context, '/profile');
              break;
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.icon, color: color),
            const SizedBox(height: 4),
            Text(
              widget.label,
              style: GoogleFonts.poppins(fontSize: 12, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
