import 'package:flutter/material.dart';

class ArticlesScreen extends StatelessWidget {
  const ArticlesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leren'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildCategoryCard(
            context,
            title: 'Over Ons',
            subtitle: 'Leer Mandy kennen',
            icon: Icons.person,
          ),
          const SizedBox(height: 12),
          _buildCategoryCard(
            context,
            title: 'Tips & Tricks',
            subtitle: '12 artikelen',
            icon: Icons.lightbulb_outline,
          ),
          const SizedBox(height: 12),
          _buildCategoryCard(
            context,
            title: 'Koken zonder Pakjes',
            subtitle: '8 artikelen',
            icon: Icons.shopping_bag_outlined,
          ),
          const SizedBox(height: 12),
          _buildCategoryCard(
            context,
            title: 'Altijd in Voorraad',
            subtitle: '5 artikelen',
            icon: Icons.kitchen_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          // TODO: Navigate to article list
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Opening $title...')),
          );
        },
      ),
    );
  }
}
