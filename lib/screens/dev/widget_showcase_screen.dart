import 'package:flutter/material.dart';

import '../../widgets/common/error_widget.dart';
import '../../widgets/common/fashion_store_button.dart';
import '../../widgets/common/fashion_store_text_field.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/home/category_chip.dart';
import '../../widgets/products/product_card.dart';

class WidgetShowcaseScreen extends StatefulWidget {
  const WidgetShowcaseScreen({super.key});

  @override
  State<WidgetShowcaseScreen> createState() => _WidgetShowcaseScreenState();
}

class _WidgetShowcaseScreenState extends State<WidgetShowcaseScreen> {
  final TextEditingController _fieldController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _favorite = false;
  int _selectedCategory = 0;

  final List<String> _categories = <String>[
    'Women',
    'Men',
    'Outerwear',
    'Accessories',
  ];

  @override
  void dispose() {
    _fieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Widget Showcase')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text('Buttons', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          FashionStoreButton(
            label: 'Primary Action',
            icon: Icons.shopping_bag_outlined,
            onPressed: () {},
          ),
          const SizedBox(height: 10),
          FashionStoreButton(
            label: 'Secondary Action',
            variant: FashionStoreButtonVariant.secondary,
            onPressed: () {},
          ),
          const SizedBox(height: 10),
          FashionStoreButton(
            label: 'Outlined Action',
            variant: FashionStoreButtonVariant.outlined,
            onPressed: () {},
          ),
          const SizedBox(height: 24),
          Text('Text Field', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          Form(
            key: _formKey,
            child: FashionStoreTextField(
              controller: _fieldController,
              label: 'Email Address',
              keyboardType: TextInputType.emailAddress,
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email is required';
                }

                return null;
              },
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () {
                _formKey.currentState?.validate();
              },
              child: const Text('Validate Field'),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Category Chips',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List<Widget>.generate(_categories.length, (int index) {
              return CategoryChip(
                label: _categories[index],
                selected: _selectedCategory == index,
                onTap: () {
                  setState(() {
                    _selectedCategory = index;
                  });
                },
              );
            }),
          ),
          const SizedBox(height: 24),
          Text(
            'Product Card',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 220,
            child: ProductCard(
              name: 'Linen Blend Relaxed Blazer',
              price: 79.0,
              imageUrl:
                  'https://images.unsplash.com/photo-1483985988355-763728e1935b?auto=format&fit=crop&w=800&q=80',
              isFavorite: _favorite,
              onFavoriteTap: () {
                setState(() {
                  _favorite = !_favorite;
                });
              },
              onTap: () {},
            ),
          ),
          const SizedBox(height: 24),
          Text('Loading', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          const SizedBox(
            height: 90,
            child: LoadingIndicator(message: 'Loading featured items...'),
          ),
          const SizedBox(height: 24),
          Text(
            'Error State',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          AppErrorWidget(
            message: 'Could not load products. Please check your connection.',
            onRetry: () {},
          ),
        ],
      ),
    );
  }
}
