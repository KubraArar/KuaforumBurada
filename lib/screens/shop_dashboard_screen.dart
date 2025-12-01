import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/shop_model.dart';
import 'login_screen.dart';

class ShopDashboardScreen extends StatelessWidget {
  const ShopDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final shop = state.currentShop;

    if (shop == null) {
      return const Scaffold(body: Center(child: Text('Giriş yapılmadı.')));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(shop.shopName), // Shop Name prominently
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              state.logoutShop();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoCard(shop),
            const SizedBox(height: 24),
            const Text(
              'Hizmet Kataloğu',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildServiceList(shop),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Edit profile logic (mock)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Profil düzenleme yakında eklenecek.')),
          );
        },
        child: const Icon(Icons.edit),
      ),
    );
  }

  Widget _buildInfoCard(ShopProfile shop) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dükkan Sahibi: ${shop.legalOwnerName}',
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Konum: ${shop.location}',
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            Text('Telefon: ${shop.phoneNumber}',
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            Text('Çalışan Sayısı: ${shop.employeeCount}',
                style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceList(ShopProfile shop) {
    if (shop.services.isEmpty) {
      return const Text('Henüz hizmet eklenmemiş.');
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: shop.services.length,
      itemBuilder: (context, index) {
        final service = shop.services[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(service.name),
            trailing: Text('${service.price.toStringAsFixed(2)} TL',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Color(0xFFEA004B))),
          ),
        );
      },
    );
  }
}
