import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:typed_data';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/image_compressor.dart';
import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../providers/product_provider.dart';
import '../../services/storage_service.dart';

class AdminAddProductScreen extends StatefulWidget {
  final String? productId;
  const AdminAddProductScreen({super.key, this.productId});
  @override
  State<AdminAddProductScreen> createState() => _AdminAddProductScreenState();
}

class _AdminAddProductScreenState extends State<AdminAddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _discountCtrl = TextEditingController();
  final _fabricCtrl = TextEditingController();
  final _occasionCtrl = TextEditingController();
  final _colourCtrl = TextEditingController();
  final _careCtrl = TextEditingController();
  final _lengthCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final StorageService _storage = StorageService();

  String? _selectedCategoryId;
  List<String> _selectedTags = [];
  List<Uint8List> _newImages = [];
  List<String> _existingImageUrls = [];
  bool _isSaving = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.productId != null) {
      _isEditing = true;
      _loadProduct();
    }
  }

  Future<void> _loadProduct() async {
    final product = await context.read<ProductProvider>().getProduct(widget.productId!);
    if (product != null && mounted) {
      setState(() {
        _nameCtrl.text = product.name;
        _priceCtrl.text = product.price.toString();
        _discountCtrl.text = product.discountPrice > 0 ? product.discountPrice.toString() : '';
        _fabricCtrl.text = product.fabric;
        _occasionCtrl.text = product.occasion;
        _colourCtrl.text = product.colour;
        _careCtrl.text = product.careInstructions;
        _lengthCtrl.text = product.length;
        _stockCtrl.text = product.stock.toString();
        _selectedCategoryId = product.categoryId;
        _selectedTags = List<String>.from(product.tags);
        _existingImageUrls = List<String>.from(product.imageUrls);
      });
    }
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage(imageQuality: 80);
    for (var file in pickedFiles) {
      final bytes = await file.readAsBytes();
      final compressed = await ImageCompressor.compress(bytes);
      if (compressed != null) {
        setState(() => _newImages.add(compressed));
      }
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select a category')));
      return;
    }
    setState(() => _isSaving = true);

    try {
      final provider = context.read<ProductProvider>();
      List<String> imageUrls = List<String>.from(_existingImageUrls);

      // Upload new images
      if (_newImages.isNotEmpty) {
        final productId = widget.productId ?? DateTime.now().millisecondsSinceEpoch.toString();
        final newUrls = await _storage.uploadImages('products/$productId', _newImages);
        imageUrls.addAll(newUrls);
      }

      final product = ProductModel(
        id: widget.productId ?? '',
        name: _nameCtrl.text.trim(),
        categoryId: _selectedCategoryId!,
        price: double.parse(_priceCtrl.text),
        discountPrice: _discountCtrl.text.isNotEmpty ? double.parse(_discountCtrl.text) : 0,
        imageUrls: imageUrls,
        fabric: _fabricCtrl.text.trim(),
        occasion: _occasionCtrl.text.trim(),
        colour: _colourCtrl.text.trim(),
        careInstructions: _careCtrl.text.trim(),
        length: _lengthCtrl.text.trim(),
        tags: _selectedTags,
        stock: int.parse(_stockCtrl.text),
      );

      if (_isEditing) {
        await provider.updateProduct(widget.productId!, product.toJson());
      } else {
        await provider.addProduct(product);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isEditing ? 'Product updated!' : 'Product added!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
    setState(() => _isSaving = false);
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _priceCtrl.dispose(); _discountCtrl.dispose();
    _fabricCtrl.dispose(); _occasionCtrl.dispose(); _colourCtrl.dispose();
    _careCtrl.dispose(); _lengthCtrl.dispose(); _stockCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Product' : 'Add Product')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image picker
              const Text('Images', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SizedBox(
                height: 120,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ..._existingImageUrls.map((url) => _buildImageTile(networkUrl: url)),
                    ..._newImages.asMap().entries.map((e) => _buildImageTile(bytes: e.value, index: e.key)),
                    GestureDetector(
                      onTap: _pickImages,
                      child: Container(
                        width: 100, height: 100,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.divider, width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [Icon(Icons.add_photo_alternate, color: AppColors.primary, size: 32), Text('Add', style: TextStyle(fontSize: 12))],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Product Name'), validator: (v) => v!.isEmpty ? 'Required' : null),
              const SizedBox(height: 12),

              // Category dropdown
              Consumer<ProductProvider>(
                builder: (context, provider, _) {
                  return DropdownButtonFormField<String>(
                    value: _selectedCategoryId,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: provider.categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                    onChanged: (v) => setState(() => _selectedCategoryId = v),
                    validator: (v) => v == null ? 'Select category' : null,
                  );
                },
              ),
              const SizedBox(height: 12),

              Row(children: [
                Expanded(child: TextFormField(controller: _priceCtrl, decoration: const InputDecoration(labelText: 'Price (₹)'), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Required' : null)),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(controller: _discountCtrl, decoration: const InputDecoration(labelText: 'Discount Price'), keyboardType: TextInputType.number)),
              ]),
              const SizedBox(height: 12),

              Row(children: [
                Expanded(child: TextFormField(controller: _fabricCtrl, decoration: const InputDecoration(labelText: 'Fabric'))),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(controller: _occasionCtrl, decoration: const InputDecoration(labelText: 'Occasion'))),
              ]),
              const SizedBox(height: 12),

              Row(children: [
                Expanded(child: TextFormField(controller: _colourCtrl, decoration: const InputDecoration(labelText: 'Colour'))),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(controller: _lengthCtrl, decoration: const InputDecoration(labelText: 'Length'))),
              ]),
              const SizedBox(height: 12),

              TextFormField(controller: _careCtrl, decoration: const InputDecoration(labelText: 'Care Instructions'), maxLines: 3),
              const SizedBox(height: 12),

              TextFormField(controller: _stockCtrl, decoration: const InputDecoration(labelText: 'Stock Quantity'), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Required' : null),
              const SizedBox(height: 16),

              // Tags
              const Text('Tags', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: AppStrings.productTags.map((tag) {
                  final selected = _selectedTags.contains(tag);
                  return FilterChip(
                    label: Text(tag),
                    selected: selected,
                    selectedColor: AppColors.gold,
                    onSelected: (val) {
                      setState(() {
                        if (val) { _selectedTags.add(tag); } else { _selectedTags.remove(tag); }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity, height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProduct,
                  child: _isSaving
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(_isEditing ? 'Update Product' : 'Add Product'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageTile({String? networkUrl, Uint8List? bytes, int? index}) {
    return Container(
      width: 100, height: 100,
      margin: const EdgeInsets.only(right: 8),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: networkUrl != null
                ? CachedNetworkImage(imageUrl: networkUrl, width: 100, height: 100, fit: BoxFit.cover)
                : Image.memory(bytes!, width: 100, height: 100, fit: BoxFit.cover),
          ),
          Positioned(
            top: 4, right: 4,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  if (networkUrl != null) { _existingImageUrls.remove(networkUrl); }
                  else if (index != null) { _newImages.removeAt(index); }
                });
              },
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                child: const Icon(Icons.close, color: Colors.white, size: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
