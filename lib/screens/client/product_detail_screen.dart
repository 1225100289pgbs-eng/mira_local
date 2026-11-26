import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/business.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import '../../widgets/photo_box.dart';
import '../../widgets/status_badge.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    super.key,
    required this.businessId,
    required this.productId,
  });

  final String businessId;
  final String productId;

  Product? _find(Business b, String id) {
    for (final x in b.products) {
      if (x.id == id) return x;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final b = state.businessById(businessId);
    final product = b == null ? null : _find(b, productId);

    if (b == null || product == null || !b.visibleToClients) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState('Este producto ya no está disponible.'),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Producto')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          PhotoBox(label: product.photo, aspectRatio: 4 / 3, large: true),
          const SizedBox(height: 16),
          Text(product.name, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(formatPrice(product.price),
              style: AppTheme.titulo(24, color: AppColors.terracota)),
          const SizedBox(height: 10),
          StatusBadge(
            text: product.available ? 'Disponible' : 'Agotado',
            color: product.available ? AppColors.exito : AppColors.gris,
          ),
          const SectionTitle('Especificaciones'),
          AppCard(
            child: SizedBox(
              width: double.infinity,
              child: Text(
                product.spec.trim().isEmpty
                    ? 'El vendedor no agregó especificaciones.'
                    : product.spec,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: product.spec.trim().isEmpty
                      ? AppColors.gris
                      : AppColors.tinta,
                ),
              ),
            ),
          ),
          const SectionTitle('Vendido por'),
          Text(b.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(b.zone, style: const TextStyle(color: AppColors.gris)),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Volver al negocio',
            outlined: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}