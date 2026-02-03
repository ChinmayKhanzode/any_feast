import 'package:any_feast/widgets/navigation/nav_item.dart';
import 'package:flutter/material.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  const CustomBottomNavBar({
    Key? key,
    required this.selectedIndex,
    required this.onItemSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomAppBar(
        color: Colors.white,
        elevation: 0,
        notchMargin: 8,
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              NavItem(
                icon: Icons.home,
                label: 'Home',
                isSelected: selectedIndex == 0,
                onTap: () => onItemSelected(0),
              ),
              NavItem(
                icon: Icons.menu_book_outlined,
                label: 'Recipes',
                isSelected: selectedIndex == 1,
                onTap: () => onItemSelected(1),
              ),
              const SizedBox(width: 30),
              NavItem(
                icon: Icons.storefront_outlined,
                label: 'Shop',
                isSelected: selectedIndex == 3,
                onTap: () => onItemSelected(3),
              ),
              NavItem(
                icon: Icons.shopping_cart_outlined,
                label: 'Cart',
                isSelected: selectedIndex == 4,
                onTap: () => onItemSelected(4),
                badge: '0',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
