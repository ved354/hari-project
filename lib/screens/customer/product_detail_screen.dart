import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../models/product_model.dart';
import '../../models/review_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/analytics_service.dart';
import '../../widgets/rating_bar.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final PageController _pageController = PageController();
  final FirestoreService _firestoreService = FirestoreService();
  final AnalyticsService _analytics = AnalyticsService();
  ProductModel? _product;
  List<ReviewModel> _reviews = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  Future<void> _loadProduct() async {
    final product = await _firestoreService.getProduct(widget.productId);
    if (product != null) {
      _firestoreService.incrementProductViews(widget.productId);
      _analytics.logProductView(widget.productId, product.name);
      final reviews = await _firestoreService.getProductReviews(widget.productId);
      if (mounted) setState(() { _product = product; _reviews = reviews; _isLoading = false; });
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() { _pageController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    if (_product == null) return Scaffold(appBar: AppBar(), body: const Center(child: Text('Product not found')));

    final product = _product!;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Image Gallery
          SliverAppBar(
            expandedHeight: 400,
            pinned: true,
            actions: [
              IconButton(icon: const Icon(Icons.share), onPressed: () {
                Share.share('Check out ${product.name} at ₹${product.effectivePrice.toStringAsFixed(0)} from Suresh Handlooms!');
              }),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: product.imageUrls.isNotEmpty
                  ? Stack(
                      children: [
                        PageView.builder(
                          controller: _pageController,
                          itemCount: product.imageUrls.length,
                          itemBuilder: (_, index) => GestureDetector(
                            onTap: () => _showFullScreenGallery(index),
                            child: CachedNetworkImage(imageUrl: product.imageUrls[index], fit: BoxFit.cover),
                          ),
                        ),
                        if (product.imageUrls.length > 1)
                          Positioned(
                            bottom: 16, left: 0, right: 0,
                            child: Center(child: SmoothPageIndicator(
                              controller: _pageController,
                              count: product.imageUrls.length,
                              effect: const WormEffect(dotWidth: 8, dotHeight: 8, activeDotColor: AppColors.primary, dotColor: Colors.white54),
                            )),
                          ),
                      ],
                    )
                  : Container(color: AppColors.shimmerBase, child: const Icon(Icons.image, size: 64, color: AppColors.textLight)),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name and price
                  Text(product.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(children: [
                    Text('₹${product.effectivePrice.toStringAsFixed(0)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    if (product.hasDiscount) ...[
                      const SizedBox(width: 8),
                      Text('₹${product.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 16, color: AppColors.textLight, decoration: TextDecoration.lineThrough)),
                      const SizedBox(width: 8),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(4)),
                        child: Text('${product.discountPercent}% OFF', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                    ],
                  ]),
                  const SizedBox(height: 8),
                  if (product.avgRating > 0) Row(children: [
                    RatingBar(rating: product.avgRating, starSize: 18),
                    const SizedBox(width: 8),
                    Text('${product.avgRating} (${_reviews.length} reviews)', style: const TextStyle(color: AppColors.textSecondary)),
                  ]),
                  const SizedBox(height: 16),

                  // Tags
                  Wrap(spacing: 8, children: [
                    if (product.fabric.isNotEmpty) _chip(product.fabric),
                    if (product.occasion.isNotEmpty) _chip(product.occasion),
                    if (product.colour.isNotEmpty) _chip(product.colour),
                    ...product.tags.map((t) => _chip(t)),
                  ]),
                  const SizedBox(height: 16),

                  // Details
                  if (product.length.isNotEmpty) _detailRow('Length', product.length),
                  if (product.fabric.isNotEmpty) _detailRow('Fabric', product.fabric),
                  if (product.occasion.isNotEmpty) _detailRow('Occasion', product.occasion),
                  if (product.colour.isNotEmpty) _detailRow('Colour', product.colour),

                  // Care Instructions
                  if (product.careInstructions.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    ExpansionTile(
                      title: const Text('Care Instructions', style: TextStyle(fontWeight: FontWeight.w600)),
                      children: [Padding(padding: const EdgeInsets.all(16), child: Text(product.careInstructions))],
                    ),
                  ],

                  // Reviews
                  const SizedBox(height: 16),
                  Text('Reviews (${_reviews.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (_reviews.isEmpty) const Text('No reviews yet. Be the first!', style: TextStyle(color: AppColors.textLight))
                  else ..._reviews.take(5).map((r) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(padding: const EdgeInsets.all(12), child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Text(r.userName.isNotEmpty ? r.userName : 'Customer', style: const TextStyle(fontWeight: FontWeight.w600)),
                          const Spacer(),
                          RatingBar(rating: r.rating.toDouble(), starSize: 14),
                        ]),
                        if (r.comment.isNotEmpty) ...[const SizedBox(height: 4), Text(r.comment)],
                      ],
                    )),
                  )),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: const Offset(0, -2))]),
        child: Row(children: [
          // Wishlist button
          Consumer<AuthProvider>(
            builder: (context, auth, _) => IconButton(
              icon: Icon(auth.isInWishlist(product.id) ? Icons.favorite : Icons.favorite_border,
                  color: auth.isInWishlist(product.id) ? AppColors.error : AppColors.textLight, size: 28),
              onPressed: () => auth.toggleWishlist(product.id),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.shopping_cart),
              label: const Text('Add to Cart'),
              onPressed: product.stock > 0 ? () {
                context.read<CartProvider>().addToCart(product);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to cart!'), duration: Duration(seconds: 1)));
              } : null,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _chip(String label) => Chip(label: Text(label, style: const TextStyle(fontSize: 12)), padding: EdgeInsets.zero, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap);

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondary)), Text(value)]),
  );

  void _showFullScreenGallery(int initialIndex) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: PhotoViewGallery.builder(
        pageController: PageController(initialPage: initialIndex),
        itemCount: _product!.imageUrls.length,
        builder: (_, index) => PhotoViewGalleryPageOptions(imageProvider: CachedNetworkImageProvider(_product!.imageUrls[index]), minScale: PhotoViewComputedScale.contained),
      ),
    )));
  }
}
