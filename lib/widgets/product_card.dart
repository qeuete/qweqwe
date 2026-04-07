import 'package:flutter/material.dart';
import '../models/product.dart';


class ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback onAddToCart;
  final bool isInCart;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const ProductCard({
    super.key,
    required this.product,
    required this.onAddToCart,
    this.isInCart = false,
    this.isFavorite = false,
    required this.onToggleFavorite,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  // Переменная для контроля масштаба
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Увеличиваем при нажатии (down)
      onTapDown: (_) => setState(() => _scale = 1.05),
      // Возвращаем в исходное при отмене или завершении
      onTapUp: (_) => setState(() => _scale = 1.0),
      onTapCancel: () => setState(() => _scale = 1.0),
      onTap: () {
        // Тут можно добавить переход на страницу товара, если нужно
      },
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        child: Card(
          elevation: _scale > 1.0 ? 8 : 0, // Добавляем тень при увеличении
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.grey.withOpacity(0.2)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🖼 Картинка
              Expanded(
                flex: 5,
                child: Stack(
                  children: [
                    Image.network(
                      widget.product.imageUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: Colors.grey[100],
                        child: const Icon(Icons.fastfood, color: Colors.grey),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: widget.onToggleFavorite,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.favorite,
                            size: 18,
                            color: widget.isFavorite ? Colors.red : Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              /// 📦 Контент
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.product.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.grey[600], fontSize: 11, height: 1.2),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${widget.product.price} ₽',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          
                          /// 🟢 Кнопка добавления
                          Material(
                            color: widget.isInCart ? Colors.green.shade400 : Colors.green.shade600,
                            borderRadius: BorderRadius.circular(10),
                            child: InkWell(
                              onTap: widget.onAddToCart,
                              borderRadius: BorderRadius.circular(10),
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  child: widget.isInCart
                                      ? const Icon(Icons.check, key: ValueKey('check'), color: Colors.white, size: 18)
                                      : const Icon(Icons.add, key: ValueKey('add'), color: Colors.white, size: 18),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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