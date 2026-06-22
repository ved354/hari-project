import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/category_card.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Collections')),
      body: Consumer<ProductProvider>(
        builder: (context, provider, _) {
          final categories = provider.categories.where((c) => c.visible).toList();
          if (categories.isEmpty) return const Center(child: Text('No categories'));
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: 0.85, crossAxisSpacing: 12, mainAxisSpacing: 12,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              return CategoryCard(
                category: cat,
                onTap: () => Navigator.pushNamed(context, '/products', arguments: {'categoryId': cat.id, 'categoryName': cat.name}),
              );
            },
          );
        },
      ),
    );
  }
}
