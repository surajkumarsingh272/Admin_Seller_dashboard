import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/user_entity.dart';
import '../../providers/seller_provider.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/app_error_widget.dart';
import '../../../routes/app_router.dart';

class SellerListScreen extends StatefulWidget {
  const SellerListScreen({super.key});

  @override
  State<SellerListScreen> createState() => _SellerListScreenState();
}

class _SellerListScreenState extends State<SellerListScreen> {
  @override
  void initState() {
    super.initState();
    _loadSellers();
  }

  Future<void> _loadSellers() async {
    await context.read<SellerProvider>().loadSellers();
  }

  Future<void> _handleDeactivate(UserEntity seller) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Deactivate Seller'),
        content: Text(
          'Are you sure you want to deactivate "${seller.email}"?\n\nThey will not be able to login and their products will be hidden.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Deactivate',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success =
      await context.read<SellerProvider>().deactivateSeller(seller.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? '${seller.email} has been deactivated.'
                  : 'Failed to deactivate seller.',
            ),
            backgroundColor: success ? Colors.orange : Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sellerProvider = context.watch<SellerProvider>();

    Widget body;

    if (sellerProvider.status == SellerStatus.loading) {
      body = const LoadingWidget(message: 'Loading sellers...');
    } else if (sellerProvider.status == SellerStatus.error) {
      body = AppErrorWidget(
        message: sellerProvider.errorMessage ?? 'Something went wrong.',
        onRetry: _loadSellers,
      );
    } else if (sellerProvider.sellers.isEmpty) {
      body = EmptyStateWidget(
        message: 'No sellers found.\nCreate a seller from the dashboard.',
        icon: Icons.people_outline,
        actionLabel: 'Create Seller',
        onAction: () =>
            Navigator.pushNamed(context, AppRouter.createSeller)
                .then((_) => _loadSellers()),
      );
    } else {
      final activeSellers =
      sellerProvider.sellers.where((s) => s.isActive).toList();
      final inactiveSellers =
      sellerProvider.sellers.where((s) => !s.isActive).toList();

      body = RefreshIndicator(
        onRefresh: _loadSellers,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _SummaryChip(
                    label: 'Total: ${sellerProvider.sellers.length}',
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  _SummaryChip(
                    label: 'Active: ${activeSellers.length}',
                    color: Colors.green,
                  ),
                  const SizedBox(width: 8),
                  _SummaryChip(
                    label: 'Inactive: ${inactiveSellers.length}',
                    color: Colors.grey,
                  ),
                ],
              ),
            ),

            if (activeSellers.isNotEmpty) ...[
              _SectionHeader(
                title: 'Active Sellers (${activeSellers.length})',
                color: Colors.green,
              ),
              ...activeSellers.map(
                    (seller) => _SellerCard(
                  seller: seller,
                  onDeactivate: () => _handleDeactivate(seller),
                ),
              ),
            ],

            if (inactiveSellers.isNotEmpty) ...[
              const SizedBox(height: 8),
              _SectionHeader(
                title: 'Deactivated Sellers (${inactiveSellers.length})',
                color: Colors.grey,
              ),
              ...inactiveSellers.map(
                    (seller) => _SellerCard(
                  seller: seller,
                  onDeactivate: null,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seller List'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_outlined),
            tooltip: 'Create Seller',
            onPressed: () =>
                Navigator.pushNamed(context, AppRouter.createSeller)
                    .then((_) => _loadSellers()),
          ),
        ],
      ),
      body: body,
    );
  }
}



class _SectionHeader extends StatelessWidget {
  final String title;
  final Color color;

  const _SectionHeader({required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final Color color;

  const _SummaryChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.4)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}


class _SellerCard extends StatelessWidget {
  final UserEntity seller;
  final VoidCallback? onDeactivate;

  const _SellerCard({
    required this.seller,
    required this.onDeactivate,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = seller.isActive;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isActive
              ? Colors.green.withOpacity(0.25)
              : Colors.grey.withOpacity(0.25),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [

            CircleAvatar(
              radius: 24,
              backgroundColor:
              isActive ? Colors.green.shade100 : Colors.grey.shade200,
              child: Text(
                seller.email[0].toUpperCase(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isActive ? Colors.green.shade700 : Colors.grey,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),


            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    seller.email,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        isActive
                            ? Icons.check_circle_outline
                            : Icons.cancel_outlined,
                        size: 13,
                        color: isActive ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isActive ? 'Active' : 'Deactivated',
                        style: TextStyle(
                          fontSize: 12,
                          color: isActive ? Colors.green : Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (seller.isFirstLogin) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                                color: Colors.orange.shade200),
                          ),
                          child: Text(
                            'Never logged in',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.orange.shade700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            if (onDeactivate != null)
              TextButton.icon(
                onPressed: onDeactivate,
                icon: const Icon(Icons.block, size: 16),
                label: const Text('Deactivate'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                ),
              )
            else
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Inactive',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}