import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import '../main.dart';
import '../models/shop_model.dart';
import '../widgets/legal_consent_checkbox.dart';
import 'shop_dashboard_screen.dart';

class ShopRegisterScreen extends StatefulWidget {
  const ShopRegisterScreen({super.key});

  @override
  State<ShopRegisterScreen> createState() => _ShopRegisterScreenState();
}

class _ShopRegisterScreenState extends State<ShopRegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _shopNameController = TextEditingController();
  final _locationController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _taxIdController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _employeeCountController = TextEditingController();

  // State
  bool _isLegalAccepted = false;
  List<ShopService> _services = [];
  List<OperatingHours> _operatingHours = [
    OperatingHours(day: 'Pazartesi'),
    OperatingHours(day: 'Salı'),
    OperatingHours(day: 'Çarşamba'),
    OperatingHours(day: 'Perşembe'),
    OperatingHours(day: 'Cuma'),
    OperatingHours(day: 'Cumartesi'),
    OperatingHours(day: 'Pazar', isOpen: false),
  ];

  // Image Picker
  final ImagePicker _picker = ImagePicker();
  List<String> _selectedImageBase64s = [];

  Future<void> _pickImage() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      for (var image in images) {
        final bytes = await image.readAsBytes();
        final base64String = base64Encode(bytes);
        setState(() {
          _selectedImageBase64s.add(base64String);
        });
      }
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImageBase64s.removeAt(index);
    });
  }

  void _addService() {
    setState(() {
      _services.add(ShopService(name: '', price: 0));
    });
  }

  void _removeService(int index) {
    setState(() {
      _services.removeAt(index);
    });
  }

  void _handleRegister() {
    if (_formKey.currentState!.validate() && _isLegalAccepted) {
      _formKey.currentState!.save();

      final shop = ShopProfile(
        id: const Uuid().v4(),
        shopName: _shopNameController.text,
        legalOwnerName: _ownerNameController.text,
        taxId: _taxIdController.text,
        location: _locationController.text,
        phoneNumber: _phoneController.text,
        email: _emailController.text,
        password: _passwordController.text,
        employeeCount: int.tryParse(_employeeCountController.text) ?? 1,
        operatingHours: _operatingHours,
        services: _services,
        photoUrls: _selectedImageBase64s,
      );

      final success =
          Provider.of<AppState>(context, listen: false).registerShop(shop);

      if (success) {
        // Auto login
        Provider.of<AppState>(context, listen: false)
            .loginShop(shop.email, shop.password);
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const ShopDashboardScreen()),
          (route) => false,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Dükkan kaydı başarıyla oluşturuldu!'),
              backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Bu e-posta ile kayıtlı bir dükkan zaten var.'),
              backgroundColor: Colors.red),
        );
      }
    } else if (!_isLegalAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Lütfen yasal metinleri onaylayın.'),
            backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dükkan Kaydı')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Temel Bilgiler'),
              TextFormField(
                controller: _shopNameController,
                decoration: const InputDecoration(
                    labelText: 'Dükkan Adı (Değiştirilemez)'),
                validator: (val) => val!.isEmpty ? 'Gerekli' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ownerNameController,
                decoration:
                    const InputDecoration(labelText: 'Yasal Sahip Adı Soyadı'),
                validator: (val) => val!.isEmpty ? 'Gerekli' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _taxIdController,
                decoration: const InputDecoration(labelText: 'Vergi Kimlik No'),
                validator: (val) => val!.isEmpty ? 'Gerekli' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Adres / Konum'),
                validator: (val) => val!.isEmpty ? 'Gerekli' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(labelText: 'Telefon'),
                      keyboardType: TextInputType.phone,
                      validator: (val) => val!.isEmpty ? 'Gerekli' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _employeeCountController,
                      decoration:
                          const InputDecoration(labelText: 'Çalışan Sayısı'),
                      keyboardType: TextInputType.number,
                      validator: (val) => val!.isEmpty ? 'Gerekli' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Giriş Bilgileri'),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'E-posta'),
                keyboardType: TextInputType.emailAddress,
                validator: (val) =>
                    !val!.contains('@') ? 'Geçersiz e-posta' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Şifre'),
                obscureText: true,
                validator: (val) => val!.length < 6 ? 'En az 6 karakter' : null,
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Çalışma Saatleri'),
              _buildOperatingHours(),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionTitle('Hizmetler ve Fiyatlar'),
                  IconButton(
                      onPressed: _addService,
                      icon: const Icon(Icons.add_circle,
                          color: Color(0xFFEA004B))),
                ],
              ),
              ..._services.asMap().entries.map((entry) {
                final index = entry.key;
                final service = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            initialValue: service.name,
                            decoration:
                                const InputDecoration(labelText: 'Hizmet Adı'),
                            onChanged: (val) => service.name = val,
                            validator: (val) => val!.isEmpty ? 'Gerekli' : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 1,
                          child: TextFormField(
                            initialValue: service.price == 0
                                ? ''
                                : service.price.toString(),
                            decoration:
                                const InputDecoration(labelText: 'Fiyat (TL)'),
                            keyboardType: TextInputType.number,
                            onChanged: (val) =>
                                service.price = double.tryParse(val) ?? 0,
                            validator: (val) => val!.isEmpty ? 'Gerekli' : null,
                          ),
                        ),
                        IconButton(
                            onPressed: () => _removeService(index),
                            icon: const Icon(Icons.delete, color: Colors.red)),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 24),
              _buildSectionTitle('Fotoğraflar'),
              OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.add_a_photo),
                label: const Text('Fotoğraf Ekle'),
              ),
              const SizedBox(height: 12),
              if (_selectedImageBase64s.isNotEmpty)
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _selectedImageBase64s.length,
                    itemBuilder: (context, index) {
                      return Stack(
                        children: [
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: MemoryImage(
                                    base64Decode(_selectedImageBase64s[index])),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: GestureDetector(
                              onTap: () => _removeImage(index),
                              child: const CircleAvatar(
                                radius: 12,
                                backgroundColor: Colors.red,
                                child: Icon(Icons.close,
                                    size: 16, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              const SizedBox(height: 24),
              LegalConsentCheckbox(
                isChecked: _isLegalAccepted,
                onChanged: (val) {
                  setState(() {
                    _isLegalAccepted = val ?? false;
                  });
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isLegalAccepted ? _handleRegister : null,
                  child: const Text('Kaydı Tamamla'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title,
          style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFFEA004B))),
    );
  }

  Widget _buildOperatingHours() {
    return Column(
      children: _operatingHours.map((hours) {
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(hours.day,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Switch(
                      value: hours.isOpen,
                      onChanged: (val) {
                        setState(() {
                          hours.isOpen = val;
                        });
                      },
                      activeColor: const Color(0xFFEA004B),
                    ),
                  ],
                ),
                if (hours.isOpen)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildTimePickerButton(hours.start,
                          (val) => setState(() => hours.start = val)),
                      const Text('-'),
                      _buildTimePickerButton(
                          hours.end, (val) => setState(() => hours.end = val)),
                    ],
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTimePickerButton(String currentTime, Function(String) onSelect) {
    return TextButton(
      onPressed: () async {
        final time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(
            hour: int.parse(currentTime.split(':')[0]),
            minute: int.parse(currentTime.split(':')[1]),
          ),
        );
        if (time != null) {
          final formatted =
              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
          onSelect(formatted);
        }
      },
      child: Text(currentTime),
    );
  }
}
