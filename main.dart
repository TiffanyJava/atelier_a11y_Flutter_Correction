import 'dart:ffi';

import 'package:flutter/material.dart';




import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart';

void main() {
  runApp(const BikeApp());
}

// ─── Constants ───────────────────────────────────────────────────────────────
const kPrimary = Color.fromARGB(255, 8, 51, 94);
const kPrimaryDark = Color.fromARGB(255, 4, 24, 48);
const kTextDark = Color(0xFF212121);
const kTextMid = Color.fromARGB(89, 117, 117, 117);
const kTextLight = Color.fromARGB(85, 158, 158, 158);
const kDivider = Color.fromARGB(70, 245, 245, 245);
const kBgGrey = Color.fromARGB(255, 245, 245, 245);

const heroImg =
    'https://images.unsplash.com/photo-1594151549300-c5c65b7dbfa0?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=800&q=80';
const bikeImg2 =
    'https://images.unsplash.com/photo-1570665253733-063428674dea?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=800&q=80';
const bikeImg3 =
    'https://images.unsplash.com/photo-1765655381576-175ba48e756e?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=800&q=80';
const helmImg =
    'https://images.unsplash.com/photo-1749087631368-1085d100564c?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=800&q=80';

const heroImages = [heroImg, bikeImg2, bikeImg3];

// ─── App root ─────────────────────────────────────────────────────────────────
class BikeApp extends StatelessWidget {
  const BikeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VeloX Pro Bike',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
        useMaterial3: true,
      ),
      home: const BikeDetailPage(),
    );
  }
}

// ─── Main Page ────────────────────────────────────────────────────────────────
class BikeDetailPage extends StatefulWidget {
  const BikeDetailPage({super.key});

  @override
  State<BikeDetailPage> createState() => _BikeDetailPageState();
}

class _BikeDetailPageState extends State<BikeDetailPage> {
  int _activeNav = 0;
  int _heroIndex = 0;
  bool _liked = false;
  String _selectedSize = 'M';
  int _selectedColor = 0;
  int _quantity = 1;
  // delivery state selection
  String _selectedState = 'California';

  bool _toggleInsurance = true;
  bool _toggleAssembly = false;
  bool _toggleDelivery = true;

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  final _sizes = ['XS', 'S', 'M', 'L', 'XL'];
  final _colors = [
    const Color(0xFF1976D2),
    const Color(0xFFD32F2F),
    const Color(0xFF388E3C),
    const Color(0xFFF57C00),
    const Color(0xFF212121),
  ];

  int get _extrasTotal =>
      (_toggleInsurance ? 49 : 0) +
      (_toggleAssembly ? 79 : 0) +
      (_toggleDelivery ? 29 : 0);

  int get _cartTotal => (2499 + _extrasTotal) * _quantity;

  void _showSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Added to cart successfully!'),
        action: SnackBarAction(
          label: 'VIEW',
          textColor: const Color.fromARGB(255, 126, 159, 187),
          onPressed: () {},
        ),
        backgroundColor: const Color(0xFF323232),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 68),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _pincodeCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: kBgGrey,
        body: Column(
          children: [
            // ── Status Bar ──────────────────────────────────────────────────
            _StatusBar(),

            // ── AppBar ──────────────────────────────────────────────────────
            _AppBarWidget(),

            // ── Scrollable Content ──────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // Hero Carousel
                    _HeroCarousel(
                      heroIndex: _heroIndex,
                      liked: _liked,
                      onDotTap: (i) => setState(() => _heroIndex = i),
                      onLike: () => setState(() => _liked = !_liked),
                    ),
                     
                

                    // Product Card
                    _ProductCard(
                      sizes: _sizes,
                      colors: _colors,
                      selectedSize: _selectedSize,
                      selectedColor: _selectedColor,
                      quantity: _quantity,
                      onSizeSelect: (s) => setState(() => _selectedSize = s),
                      onColorSelect: (i) => setState(() => _selectedColor = i),
                      // announce quantity changes for accessibility
                      onQtyDecrease: () {
                        setState(() => _quantity = (_quantity - 1).clamp(1, 99));
                        SemanticsService.announce('Quantité: $_quantity', TextDirection.ltr);
                      },
                      onQtyIncrease: () {
                        setState(() => _quantity++);
                        SemanticsService.announce('Quantité: $_quantity', TextDirection.ltr);
                      },
                    ),

                    const SizedBox(height: 12),

                    // Specs Card
                    _SpecsCard(),

                    const SizedBox(height: 12),

                    // Gallery
                    _GalleryStrip(),

                    const SizedBox(height: 12),

                    // Add-Ons
                    _AddOnsCard(
                      toggleInsurance: _toggleInsurance,
                      toggleAssembly: _toggleAssembly,
                      toggleDelivery: _toggleDelivery,
                      extrasTotal: _extrasTotal,
                      onInsurance: (v) => setState(() => _toggleInsurance = v),
                      onAssembly: (v) => setState(() => _toggleAssembly = v),
                      onDelivery: (v) => setState(() => _toggleDelivery = v),
                    ),

                    const SizedBox(height: 12),

                    // Delivery Form (passes selected state + callback)
                    _DeliveryForm(
                      nameCtrl: _nameCtrl,
                      phoneCtrl: _phoneCtrl,
                      addressCtrl: _addressCtrl,
                      pincodeCtrl: _pincodeCtrl,
                      noteCtrl: _noteCtrl,
                      selectedState: _selectedState,
                      onStateChanged: (s) => setState(() => _selectedState = s),
                    ),

                    const SizedBox(height: 12),

                    // Action Buttons
                    _ActionButtons(
                      cartTotal: _cartTotal,
                      onAddToCart: _showSnackbar,
                    ),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),

            // ── Bottom Navigation ────────────────────────────────────────────
            _BottomNavBar(
              activeIndex: _activeNav,
              onTap: (i) => setState(() => _activeNav = i),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Status Bar ───────────────────────────────────────────────────────────────
class _StatusBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      color: kPrimaryDark,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('9:41',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w500)),
          Row(
            children: [
              // Signal bars
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [3.0, 5.0, 7.0, 9.0].asMap().entries.map((e) {
                  return Container(
                    width: 3,
                    height: e.value,
                    margin: const EdgeInsets.only(right: 1),
                    decoration: BoxDecoration(
                      color: e.key < 3
                          ? Colors.white
                          : Colors.white.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(width: 4),
              // Battery
              Container(
                width: 14,
                height: 7,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 1.5),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(1),
                  child: Container(
                    margin: const EdgeInsets.only(right: 2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}

// ─── AppBar ───────────────────────────────────────────────────────────────────
class _AppBarWidget extends StatefulWidget {
  @override
  State<_AppBarWidget> createState() => _AppBarWidgetState();
}

class _AppBarWidgetState extends State<_AppBarWidget> {
  // track selected icon indices to show outline when selected
  final Set<int> _selected = {};

  Widget _buildIcon(int index, IconData icon, {double size = 20, VoidCallback? onTap}) {
    final sel = _selected.contains(index);
    
    return GestureDetector(
      onTap: () {
        setState(() {
          if (sel) {
            _selected.remove(index);
          } else {
            _selected.add(index);
          }
        });
        if (onTap != null) onTap();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: sel ? Border.all(color: const Color.fromARGB(255, 255, 255, 255), width: 2) : null,
        ),
        child: Icon(icon, color: Colors.white, size: size),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      color: kPrimary,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          // index 0: back
          _buildIcon(0, Icons.arrow_back, size: 22, onTap: () {}),
          const Expanded(
            child: Text(
              'VeloX Pro Bike',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: 16,
                letterSpacing: 0.3,
              ),
            ),
          ),
          // index 1: search
          _buildIcon(1, Icons.search, onTap: () {}),
          // index 2: notifications
          _buildIcon(2, Icons.notifications_outlined, onTap: () {}),
          // index 3: cart
          _buildIcon(3, Icons.shopping_cart_outlined, onTap: () {}),
        ],
      ),
    );
  }
}

// ─── Hero Carousel ────────────────────────────────────────────────────────────
class _HeroCarousel extends StatelessWidget {
  final int heroIndex;
  final bool liked;
  final ValueChanged<int> onDotTap;
  final VoidCallback onLike;

  const _HeroCarousel({
    required this.heroIndex,
    required this.liked,
    required this.onDotTap,
    required this.onLike,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      child: Stack(
        children: [
          // Image
          Positioned.fill(
            child: Image.network(
              heroImages[heroIndex],
              fit: BoxFit.cover,
              loadingBuilder: (_, child, progress) =>
                  progress == null ? child : const ColoredBox(color: Color(0xFFE3F2FD)),
            ),
          ),

          // Gradient overlay
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Color(0x66000000), Colors.transparent],
                  stops: [0.0, 0.6],
                ),
              ),
            ),
          ),

          // Share button
          Positioned(
            top: 12,
            right: 56,
            child: Material(
              color: Colors.white.withOpacity(0.9),
              shape: const CircleBorder(),
              
              child: Semantics(
                button: true,
                label: 'Share product',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {},
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.share_outlined,
                        size: 18, color: Color(0xFF757575)),
                  ),
                ),
              ),
            ),
          ),

          // Like button
          Positioned(
            top: 12,
            right: 12,
            child: Material(
              color: Colors.white.withOpacity(0.9),
              shape: const CircleBorder(),
              child: Semantics(
                button: true,
                label: liked ? 'Remove from favorites' : 'Add to favorites',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    onLike();
                    //announce like/unlike action for accessibility
                    SemanticsService.announce(!liked ? 'Added to favorites' : 'Removed from favorites', TextDirection.ltr);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      liked ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                      color:
                          liked ? const Color(0xFFD32F2F) : const Color(0xFF757575),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Dots
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: heroImages.asMap().entries.map((e) {
                final selected = e.key == heroIndex;
                return Semantics(
                  label: 'Image ${e.key + 1} of ${heroImages.length}',
                  button: true,
                  selected: selected
                ,
                  child: GestureDetector(
                    onTap: () => onDotTap(e.key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: selected ? 24 : 14,
                      height: 24,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white
                            : Colors.white.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                );
            
              }).toList(),
            ),
          ),

          // NEW 2026 badge
          Positioned(
            bottom: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 156, 17, 17),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('NEW 2026',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Product Card ─────────────────────────────────────────────────────────────
class _ProductCard extends StatelessWidget {
  final List<String> sizes;
  final List<Color> colors;
  final String selectedSize;
  final int selectedColor;
  final int quantity;
  final ValueChanged<String> onSizeSelect;
  final ValueChanged<int> onColorSelect;
  final VoidCallback onQtyDecrease;
  final VoidCallback onQtyIncrease;

  const _ProductCard({
    required this.sizes,
    required this.colors,
    required this.selectedSize,
    required this.selectedColor,
    required this.quantity,
    required this.onSizeSelect,
    required this.onColorSelect,
    required this.onQtyDecrease,
    required this.onQtyIncrease,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 16, 12, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 16,
            offset: const Offset(0, -2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category + stars + title + price
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category chip + stars
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F2FD),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text('Road Bike',
                          style: TextStyle(
                              color: kPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.w500)),
                    ),
                  
                     
                    ...List.generate(5, (i) {
                      return Icon(
                        i < 4 ? Icons.star : Icons.star_border,
                        size: 12,
                        color: i < 4
                            ? const Color.fromARGB(255, 173, 89, 5)
                            : const Color.fromARGB(110, 83, 82, 82),
                      );
                    }),

                   const SizedBox(width: 4),

                    Semantics(
                      container: true,
                      label: '4 stars (248 comments)',
                      child: Text('(248)',
                          style: TextStyle(
                              color: Color.fromARGB(74, 57, 57, 57), fontSize: 11)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Semantics(header: true, 
                child: Text('VeloX Pro Carbon 2026',
                  style: TextStyle(
                      color: kTextDark,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.3),
                ),
                ),

                const SizedBox(height: 2),
                const Text(
                  'Professional grade road racing bicycle',
                  style: TextStyle(color: Color.fromARGB(255, 60, 58, 58), fontSize: 12),
                ),
                const SizedBox(height: 8),
                // Price + qty
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text('\$2,499',
                        style: TextStyle(
                            color: kPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    Semantics(
                      label: 'Original price \$3,199',
                      child: Text('\$3,199',
                          style: TextStyle(
                              color: Color.fromARGB(255, 69, 68, 68),
                              fontSize: 13,
                              decoration: TextDecoration.lineThrough)),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('-22%',
                          style: TextStyle(
                              color: Color.fromARGB(255, 12, 50, 14),
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                    ),
                    const Spacer(),
                    // Qty stepper
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                         Semantics(
                          label: 'Decrease quantity of bikes',
                          button: true,
                          child: GestureDetector(
                          
                            onTap: onQtyDecrease,
                            child: const SizedBox(
                              width: 24,
                              height: 24,
                              child: Center(
                                child: Text('−',
                                    style: TextStyle(
                                        color: kPrimary,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
                         ),

                          SizedBox(
                            width: 24,
                            child: Center(
                              child: Text('$quantity',
                                  style: const TextStyle(
                                      color: kTextDark,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ),
                          Semantics(
                            label: 'Increase quantity of bikes',
                            button: true,
                            child: GestureDetector(
                              onTap: onQtyIncrease,
                              child: const SizedBox(
                                width: 24,
                                height: 24,
                                child: Center(
                                  child: Text('+',
                                    style: TextStyle(
                                        color: kPrimary,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFF0F0F0)),

          // Size selector
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: const Text('FRAME SIZE',
                      style: TextStyle(
                          color: Color.fromARGB(255, 37, 37, 37),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8)),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: sizes.map((s) {
                    final sel = s == selectedSize;
                    return Semantics(
                      button: true,
                      selected: sel,
                      child: GestureDetector(
                        onTap: () => onSizeSelect(s),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: sel ? kPrimary : Colors.white,
                            border: Border.all(
                                color: sel ? kPrimary : const Color(0xFFBDBDBD)),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: sel
                                ? [
                                    BoxShadow(
                                      color: kPrimary.withOpacity(0.3),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                                : [],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (sel)
                                const Padding(
                                  padding: EdgeInsets.only(right: 4),
                                  child: Icon(Icons.check,
                                      size: 11, color: Colors.white),
                                ),
                              Text(s,
                                  style: TextStyle(
                                      color: sel ? Colors.white : kPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // Color selector
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: const Text('FRAME COLOR',
                      style: TextStyle(
                          color: Color.fromARGB(199, 31, 31, 31),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8)),
                ),
                const SizedBox(height: 8),
                Row(
                  children: colors.asMap().entries.map((e) {
                    final sel = e.key == selectedColor;
                    return Semantics(
                      button: true,
                      selected: sel,
                      // provide descriptive labels for color options based on their hex values instead key => of generic "Color 1", "Color 2", etc.
                      label: 'Color ${e.value == const Color(0xFF1976D2) ? 'Blue' : e.value == const Color(0xFFD32F2F) ? 'Red' : e.value == const Color(0xFF388E3C) ? 'Green' : e.value == const Color(0xFFF57C00) ? 'Orange' : 'Black'}',
                      child: GestureDetector(
                        onTap: () => onColorSelect(e.key),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 28,
                          height: 28,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: e.value,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: e.value,
                                width: 3),
                            boxShadow: sel
                                ? [
                                    BoxShadow(
                                        color: Colors.white,
                                        spreadRadius: 2,
                                        blurRadius: 0),
                                    BoxShadow(
                                        color: e.value,
                                        spreadRadius: 4,
                                        blurRadius: 0),
                                  ]
                                : [
                                    BoxShadow(
                                        color:
                                            Colors.black.withOpacity(0.25),
                                        blurRadius: 4,
                                        offset: const Offset(0, 1)),
                                  ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Specs Card ───────────────────────────────────────────────────────────────
class _SpecsCard extends StatelessWidget {
  final _features = const [
    _FeatureData(Icons.bolt, 'Carbon Fiber Frame',
        'Ultra-lightweight 900g frame for speed'),
    _FeatureData(Icons.shield_outlined, 'Shimano Ultegra 11s',
        'Precision gear shifting in all terrain'),
    _FeatureData(Icons.fitness_center, 'Total Weight: 7.2kg',
        'Race-ready build for performance'),
    _FeatureData(Icons.location_on_outlined, 'Tubeless Ready',
        'Puncture resistance with 28mm tires'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Semantics(
              header: true,
              child: const Text('KEY SPECIFICATIONS',
                style: TextStyle(
                    color: kPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8)),
          ),
          ), 
          ...List.generate(_features.length, (i) {
            final f = _features[i];
            return Column(
              children: [
                ListTile(
                  dense: true,
                  leading: Icon(f.icon, color: kPrimary, size: 20),
                  title: Text(f.title,
                      style: const TextStyle(
                          color: kTextDark,
                          fontSize: 13,
                          fontWeight: FontWeight.w500)),
                  subtitle: Text(f.subtitle,
                      style:
                          const TextStyle(color: Color.fromARGB(245, 40, 37, 37), fontSize: 11)),
                  trailing: const Icon(Icons.chevron_right,
                      color: Color(0xFFBDBDBD), size: 16),
                  onTap: () {},
                ),
                if (i < _features.length - 1)
                  const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: Color(0xFFF5F5F5)),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _FeatureData {
  final IconData icon;
  final String title;
  final String subtitle;
  const _FeatureData(this.icon, this.title, this.subtitle);
}

// ─── Gallery Strip ────────────────────────────────────────────────────────────
class _GalleryStrip extends StatefulWidget {
  const _GalleryStrip({Key? key}) : super(key: key);

  @override
  State<_GalleryStrip> createState() => _GalleryStripState();
}

class _GalleryStripState extends State<_GalleryStrip> {
  final List<String> _imgs = const [heroImg, bikeImg2, bikeImg3, helmImg];
  final ScrollController _controller = ScrollController();

  // approximate width per item including separator
  static const double _itemWidth = 90 + 8;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
//functions to prevent the complex gesture of dragging the list and instead scrolls by one item when the overlay arrow is tapped, providing a more controlled navigation through the gallery images.

  void _scrollPrevious() {
    if (!_controller.hasClients) return;
    final min = _controller.position.minScrollExtent;
    final current = _controller.offset;
    final target = (current - _itemWidth).clamp(min, 0.0);
    _controller.animateTo(target, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }
  void _scrollNext() {
    if (!_controller.hasClients) return;
    final max = _controller.position.maxScrollExtent;
    final current = _controller.offset;
    final target = (current + _itemWidth).clamp(0.0, max);
    _controller.animateTo(target, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: const Text('Gallery',
                style: TextStyle(
                    color: kTextDark,
                    fontSize: 13,
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 68,
            child: Stack(
              children: [
                ListView.separated(
                  controller: _controller,
                  scrollDirection: Axis.horizontal,
                  itemCount: _imgs.length,
                  padding: const EdgeInsets.only(right: 56), // leave space for the overlay arrow
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 90,
                      height: 68,
                      child: Image.network(
                        _imgs[i],
                        fit: BoxFit.cover,
                        loadingBuilder: (_, child, progress) =>
                            progress == null ? child : const ColoredBox(color: Color(0xFFE3F2FD)),
                      ),
                    ),
                  ),
                ),

                // single overlay arrow at the right to scroll next
                Positioned(
                  right: 1,
                  top: 0,
                  bottom: 0,
                  child: Semantics(
                    button: true,
                    label: 'Next image',
                    child: Material(
                      color: Colors.white.withOpacity(0.9),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _scrollNext,
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF111068)),
                        ),
                      ),
                    ),
                  ),
                ),

                 Positioned(
                  left: 1,
                  top: 0,
                  bottom: 0,
                  child: Semantics(
                    button: true,
                    label: 'Previous image',
                    child: Material(
                      color: Colors.white.withOpacity(0.9),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _scrollPrevious,
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.arrow_back_ios, size: 16, color: Color(0xFF111068)),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Add-Ons Card ─────────────────────────────────────────────────────────────
class _AddOnsCard extends StatelessWidget {
  final bool toggleInsurance;
  final bool toggleAssembly;
  final bool toggleDelivery;
  final int extrasTotal;
  final ValueChanged<bool> onInsurance;
  final ValueChanged<bool> onAssembly;
  final ValueChanged<bool> onDelivery;

  const _AddOnsCard({
    required this.toggleInsurance,
    required this.toggleAssembly,
    required this.toggleDelivery,
    required this.extrasTotal,
    required this.onInsurance,
    required this.onAssembly,
    required this.onDelivery,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Semantics(
              header: true,
              child: const Text('ADD-ONS & OPTIONS',
                  style: TextStyle(
                      color: kPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _AddOnRow(
                  title: 'Rider Insurance',
                  subtitle: '12-month accident coverage · +\$49',
                  value: toggleInsurance,
                  color: kPrimary,
                  onChanged: onInsurance,
                ),
                const Divider(height: 1, color: Color(0xFFF5F5F5)),
                _AddOnRow(
                  title: 'Pro Assembly',
                  subtitle: 'Expert setup & tuning · +\$79',
                  value: toggleAssembly,
                  color: const Color(0xFF388E3C),
                  onChanged: onAssembly,
                ),
                const Divider(height: 1, color: Color(0xFFF5F5F5)),
                _AddOnRow(
                  title: 'Express Delivery',
                  subtitle: '2-3 business days · +\$29',
                  value: toggleDelivery,
                  color: const Color.fromARGB(255, 224, 112, 0),
                  onChanged: onDelivery,
                ),
              ],
            ),
          ),
          // Total
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFF5F5F5),
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Extras',
                    style: TextStyle(color: Color.fromARGB(206, 59, 53, 53), fontSize: 13)),
                Text('+\$$extrasTotal',
                    style: const TextStyle(
                        color: kTextDark,
                        fontSize: 15,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddOnRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final Color color;
  final ValueChanged<bool> onChanged;

  const _AddOnRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: kTextDark,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: const TextStyle(color: Color.fromARGB(254, 79, 75, 75), fontSize: 11)),
            ],
          ),

        Semantics(
          button: true,
          toggled: value,
          label: value ? 'Remove $title' : 'Add $title',
          child: Switch(
            value: value,
            onChanged: (v) {
              SemanticsService.announce(v ? 'Added $title' : 'Removed $title', TextDirection.ltr);
              onChanged(v);
            },
            activeColor: color,
          ),
        ),
        ],
      ),
    );
  }
}

// ─── Delivery Form ────────────────────────────────────────────────────────────
class _DeliveryForm extends StatelessWidget {
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController addressCtrl;
  final TextEditingController pincodeCtrl;
  final TextEditingController noteCtrl;
  final String selectedState;
  final ValueChanged<String> onStateChanged;

  const _DeliveryForm({
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.addressCtrl,
    required this.pincodeCtrl,
    required this.noteCtrl,
    required this.selectedState,
    required this.onStateChanged,
  });

  InputDecoration _dec(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon, size: 18, color: kTextLight) : null,
      border: const OutlineInputBorder(),
      enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFBDBDBD))),
      focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: kPrimary, width: 2)),
      filled: true,
      fillColor: const Color(0xFFFAFAFA),
      labelStyle: const TextStyle(fontSize: 13),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: const Text('DELIVERY DETAILS',
                style: TextStyle(
                    color: kPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8)),
          ),
const SizedBox(height: 16),
  
Semantics(
  hint: "Please enter your full name",
  child: TextField(
    controller: nameCtrl,
    decoration: InputDecoration(
      labelText: 'Full name',
      helperText: 'Please enter your name',
    ),
  ),
),
const SizedBox(height: 12),
          Semantics(
                      hint: "Please enter a valid 10-digit phone number",
                      child: TextField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: _dec('Phone Number (10 digits)', icon: Icons.phone_outlined).copyWith(
                          helperText: phoneCtrl.text.isEmpty || RegExp(r'^\d{10}$').hasMatch(phoneCtrl.text)
                              ? null
                              : 'Please enter a valid 10-digit phone number',
                        ),
                      ),
                    ),
          const SizedBox(height: 12),
          Semantics(
            hint: "Include street, city, and any landmarks (ex : 123 Main St, Springfield)",
        
            child: TextField(
                controller: addressCtrl,
                decoration:
                    _dec('delivery address (n° street, city)', icon: Icons.location_on_outlined).copyWith(
                      helperText: 'Include street, city, and any landmarks (ex : 123 Main St, Springfield)',
                    ),),
              ),
          
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  hint: "Please enter your area's pin code (ex : 90210)",
                  child: TextField(
                    controller: pincodeCtrl,
                  
                    keyboardType: TextInputType.number,
                    decoration: _dec('Pin Code', icon: Icons.local_post_office_outlined).copyWith(
                      helperText: 'Please enter your area\'s pin code (ex : 90210)',
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  label: 'Select a state',
                  hint: 'Double tap to open the list of states',
                  child: DropdownButtonFormField<String>(
                    value: selectedState,
                    isExpanded: true,

                    decoration: const InputDecoration(
                      labelText: 'Select a state',
                      border: OutlineInputBorder(),
                      enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFFBDBDBD))),
                      filled: true,
                      fillColor: Color(0xFFFAFAFA),
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                    ),
                    items: <String>['California', 'Texas', 'New York', 'Florida', 'Illinois', 'Washington']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      onStateChanged(v);
                      // announce selection for accessibility
                      SemanticsService.announce('État $v', TextDirection.ltr);
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
              controller: noteCtrl,
              decoration: _dec('Special Instructions (optional)')),
        ],
      ),
    );
  }
}

// ─── Action Buttons ───────────────────────────────────────────────────────────
class _ActionButtons extends StatelessWidget {
  final int cartTotal;
  final VoidCallback onAddToCart;

  const _ActionButtons({required this.cartTotal, required this.onAddToCart});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          // Wishlist
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.favorite_border, size: 18),
              label: const Text('Wishlist'),
              style: OutlinedButton.styleFrom(
                foregroundColor: kPrimary,
                side: const BorderSide(color: kPrimary, width: 2),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600),
              ),
              onPressed: () {},
            ),
          ),
          const SizedBox(width: 8),
          // Add to Cart
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.shopping_cart_outlined, size: 18),
              label: Text('Add to Cart · \$$cartTotal'),
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimary,
                foregroundColor: Colors.white,
                elevation: 6,
                shadowColor: kPrimary.withOpacity(0.45),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600),
              ),
              onPressed: onAddToCart,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Bottom Navigation ────────────────────────────────────────────────────────
class _BottomNavBar extends StatefulWidget {
  final int activeIndex;
  final ValueChanged<int> onTap;

  const _BottomNavBar(
      {required this.activeIndex, required this.onTap});

  @override
  State<_BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<_BottomNavBar> {
  @override
  Widget build(BuildContext context) {
    // build items with an `activeIcon` that shows a small underline when selected
    final items = [
      BottomNavigationBarItem(
        icon: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.home_outlined),
            SizedBox(height: 4),
          ],
        ),
        activeIcon: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.home_outlined),
            const SizedBox(height: 6),
            Container(width: 20, height: 3, decoration: BoxDecoration(color: const Color.fromARGB(255, 20, 62, 104), borderRadius: BorderRadius.circular(2))),
          ],
        ),
        label: 'Home',
      ),
      BottomNavigationBarItem(
        icon: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.directions_bike_outlined),
            SizedBox(height: 4),
          ],
        ),
        activeIcon: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.directions_bike_outlined),
            const SizedBox(height: 6),
            Container(width: 20, height: 3, decoration: BoxDecoration(color: const Color.fromARGB(255, 29, 66, 104), borderRadius: BorderRadius.circular(2))),
          ],
        ),
        label: 'Bikes',
      ),
      BottomNavigationBarItem(
        icon: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.search),
            SizedBox(height: 4),
          ],
        ),
        activeIcon: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search),
            const SizedBox(height: 6),
            Container(width: 20, height: 3, decoration: BoxDecoration(color: const Color.fromARGB(255, 14, 68, 122), borderRadius: BorderRadius.circular(2))),
          ],
        ),
        label: 'Search',
      ),
      BottomNavigationBarItem(
        icon: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.favorite_border),
            SizedBox(height: 4),
          ],
        ),
        activeIcon: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.favorite_border),
            const SizedBox(height: 6),
            Container(width: 20, height: 3, decoration: BoxDecoration(color: const Color.from(alpha: 1, red: 0.035, green: 0.224, blue: 0.408), borderRadius: BorderRadius.circular(2))),
          ],
        ),
        label: 'Saved',
      ),
      BottomNavigationBarItem(
        icon: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.person_outline),
            SizedBox(height: 4),
          ],
        ),
        activeIcon: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person_outline),
            const SizedBox(height: 6),
            Container(width: 20, height: 3, decoration: BoxDecoration(color: const Color.fromARGB(255, 24, 68, 112), borderRadius: BorderRadius.circular(2))),
          ],
        ),
        label: 'Profile',
      ),
    ];
    return Container(
      decoration: BoxDecoration(
          border: Border(
              top: BorderSide(
                  color: Color.fromARGB(255, 6, 12, 84), width: 1))),
      child: BottomNavigationBar(
        currentIndex: widget.activeIndex,
        onTap: widget.onTap,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color.fromARGB(255, 19, 64, 110), 
        unselectedItemColor: const Color.fromARGB(229, 14, 15, 48), 
        selectedFontSize: 11,
        unselectedFontSize: 11,
        elevation: 10,
        items: items,
      ),
    );
   
  }
}