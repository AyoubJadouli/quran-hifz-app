import 'package:flutter/material.dart';

class NavigationButtons extends StatelessWidget {
  const NavigationButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.bookmark),
          tooltip: 'Last Read',
          onPressed: () {
            // Navigate to last read ayah
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Last Read - TODO')),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.search),
          tooltip: 'Search',
          onPressed: () {
            // Open search overlay
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Search - TODO')),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.menu),
          tooltip: 'Menu',
          onPressed: () {
            Scaffold.of(context).openEndDrawer();
          },
        ),
      ],
    );
  }
}
