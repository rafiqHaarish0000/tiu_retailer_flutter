import 'package:flutter/material.dart';
import '../data/splash_config.dart';
import '../data/splash_products.dart';

class FloatingProductCard extends StatelessWidget {
  const FloatingProductCard({super.key, required this.product});
  final SplashProduct product;
  @override
  Widget build(BuildContext context) => Container(
    key: ValueKey<String>(product.name),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .97),
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: Colors.white),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF5A2B32).withValues(alpha: .07),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    padding: const EdgeInsets.fromLTRB(4, 4, 4, 3),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: SizedBox(
            width: double.infinity,
            child: Image.asset(
              product.asset,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              cacheWidth: product.id == 'visa_card' ? 256 : null,
              semanticLabel: product.name,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          product.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 8.5,
            fontWeight: FontWeight.w600,
            color: SplashConfig.ink,
          ),
        ),
      ],
    ),
  );
}
