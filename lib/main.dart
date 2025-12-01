import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'screens/login_screen.dart';
import 'models/shop_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'screens/splash_screen.dart';
import 'screens/search_screen.dart';
import 'screens/account_settings_screen.dart';
import 'screens/promotion_codes_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initializeDateFormatting('tr_TR', null).then((_) {
    runApp(const KuaforSepetiApp());
  });
}

// --- Models ---

class Service {
  final String id;
  final String name;
  final String category;
  final double price;
  final int durationMinutes;

  Service({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.durationMinutes,
  });
}

class Hairdresser {
  final String id;
  final String name;
  final String imageUrl;
  final List<String> imageUrls;
  final double rating;
  final String location;
  final String district;
  final List<Service> services;

  Hairdresser({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.imageUrls = const [],
    required this.rating,
    required this.location,
    required this.district,
    required this.services,
  });
}

class CartItem {
  final String id;
  final Hairdresser hairdresser;
  final Service service;
  final DateTime date;
  final String time;

  CartItem({
    String? id,
    required this.hairdresser,
    required this.service,
    required this.date,
    required this.time,
  }) : id = id ?? const Uuid().v4();
}

class Appointment {
  final String id;
  final Hairdresser hairdresser;
  final Service service;
  final DateTime date;
  final String time;
  final String status; // 'Aktif', 'Tamamlandı', 'İptal Edildi'

  Appointment({
    required this.id,
    required this.hairdresser,
    required this.service,
    required this.date,
    required this.time,
    this.status = 'Aktif',
  });
}

class Campaign {
  final String id;
  final String title;
  final String description;
  final String code;
  final double discountAmount;

  Campaign({
    required this.id,
    required this.title,
    required this.description,
    required this.code,
    required this.discountAmount,
  });
}

class UserProfile {
  String name;
  String surname;
  String phone;
  String address;
  String email;
  String password;
  String creditCardNumber;
  String profilePhotoUrl;

  UserProfile({
    this.name = '',
    this.surname = '',
    this.phone = '',
    this.address = '',
    this.email = '',
    this.password = '',
    this.creditCardNumber = '',
    this.profilePhotoUrl = '',
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'surname': surname,
        'phone': phone,
        'address': address,
        'email': email,
        'password': password,
        'creditCardNumber': creditCardNumber,
        'profilePhotoUrl': profilePhotoUrl,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] ?? '',
      surname: json['surname'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      creditCardNumber: json['creditCardNumber'] ?? '',
      profilePhotoUrl: json['profilePhotoUrl'] ?? '',
    );
  }
}

// --- State Management ---

class AppState extends ChangeNotifier {
  AppState() {
    _loadData();
  }

  UserProfile userProfile = UserProfile();
  final List<UserProfile> _registeredUsers = []; // Mock Database

  bool register(String name, String surname, String address, String email,
      String password) {
    if (_registeredUsers.any((u) => u.email == email)) {
      return false;
    }
    final newUser = UserProfile(
      name: name,
      surname: surname,
      address: address,
      email: email,
      password: password,
    );
    _registeredUsers.add(newUser);
    _saveData();
    return true;
  }

  bool login(String email, String password) {
    try {
      final user = _registeredUsers
          .firstWhere((u) => u.email == email && u.password == password);
      userProfile = user;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  void logout() {
    userProfile = UserProfile(); // Reset
    notifyListeners();
  }

  // --- Shop Management ---
  ShopProfile? currentShop;
  final List<ShopProfile> _registeredShops = [];

  bool registerShop(ShopProfile shop) {
    if (_registeredShops.any((s) => s.email == shop.email)) {
      return false;
    }
    _registeredShops.add(shop);
    _saveData();
    return true;
  }

  bool loginShop(String email, String password) {
    try {
      final shop = _registeredShops
          .firstWhere((s) => s.email == email && s.password == password);
      currentShop = shop;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  void logoutShop() {
    currentShop = null;
    notifyListeners();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    // Load Users
    final usersJson = prefs.getString('users');
    if (usersJson != null) {
      final List<dynamic> decoded = jsonDecode(usersJson);
      _registeredUsers.clear();
      _registeredUsers.addAll(decoded.map((e) => UserProfile.fromJson(e)));
    }

    // Load Shops
    final shopsJson = prefs.getString('shops');
    if (shopsJson != null) {
      final List<dynamic> decoded = jsonDecode(shopsJson);
      _registeredShops.clear();
      _registeredShops.addAll(decoded.map((e) => ShopProfile.fromJson(e)));
    }
    notifyListeners();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(
        'users', jsonEncode(_registeredUsers.map((e) => e.toJson()).toList()));
    prefs.setString(
        'shops', jsonEncode(_registeredShops.map((e) => e.toJson()).toList()));
  }

  List<Hairdresser> get allHairdressers {
    final shopHairdressers = _registeredShops
        .map((shop) => Hairdresser(
              id: shop.id,
              name: shop.shopName,
              imageUrl: shop.photoUrls.isNotEmpty
                  ? shop.photoUrls.first
                  : 'https://images.unsplash.com/photo-1521590832896-76c0f2956662?w=800',
              imageUrls: shop.photoUrls.isNotEmpty
                  ? shop.photoUrls
                  : [
                      'https://images.unsplash.com/photo-1521590832896-76c0f2956662?w=800'
                    ],
              rating: 5.0,
              location: shop.location,
              district: 'Merkez',
              services: shop.services
                  .map((s) => Service(
                      id: const Uuid().v4(),
                      name: s.name,
                      category: 'Genel',
                      price: s.price,
                      durationMinutes: 30))
                  .toList(),
            ))
        .toList();

    return [...hairdressers, ...shopHairdressers];
  }

  List<CartItem> cartItems = [];
  List<Appointment> appointments = [];
  List<Campaign> campaigns = [
    Campaign(
        id: '1',
        title: 'Hoşgeldin İndirimi',
        description: 'İlk siparişine özel 50 TL indirim',
        code: 'MERHABA50',
        discountAmount: 50),
    Campaign(
        id: '2',
        title: 'Yaz Fırsatı',
        description: 'Tüm hizmetlerde 20 TL indirim',
        code: 'YAZ20',
        discountAmount: 20),
  ];

  double? appliedDiscount;
  String? appliedCouponCode;

  // Mock Data
  final List<Hairdresser> hairdressers = [
    Hairdresser(
      id: '1',
      name: 'Erkek Berberi Ali Usta',
      imageUrl:
          'https://images.unsplash.com/photo-1562322140-8baeececf3df?w=800',
      rating: 4.8,
      location: 'Kadıköy',
      district: 'Moda',
      services: [
        Service(
            id: 's1',
            name: 'Saç Kesimi',
            category: 'Saç',
            price: 250,
            durationMinutes: 30),
        Service(
            id: 's2',
            name: 'Sakal Tıraşı',
            category: 'Sakal',
            price: 150,
            durationMinutes: 20),
        Service(
            id: 's3',
            name: 'Saç Yıkama',
            category: 'Bakım',
            price: 50,
            durationMinutes: 10),
      ],
    ),
    Hairdresser(
      id: '2',
      name: 'Kadın Kuaförü Ayşe',
      imageUrl:
          'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800',
      rating: 4.9,
      location: 'Beşiktaş',
      district: 'Ortaköy',
      services: [
        Service(
            id: 's4',
            name: 'Saç Kesimi',
            category: 'Saç',
            price: 400,
            durationMinutes: 45),
        Service(
            id: 's5',
            name: 'Boya',
            category: 'Renklendirme',
            price: 800,
            durationMinutes: 120),
        Service(
            id: 's6',
            name: 'Fön',
            category: 'Şekillendirme',
            price: 200,
            durationMinutes: 30),
      ],
    ),
    Hairdresser(
      id: '3',
      name: 'Style Studio',
      imageUrl:
          'https://images.unsplash.com/photo-1585747860715-2ba37e788b70?w=800',
      rating: 4.5,
      location: 'Şişli',
      district: 'Nişantaşı',
      services: [
        Service(
            id: 's7',
            name: 'Manikür',
            category: 'Bakım',
            price: 250,
            durationMinutes: 40),
        Service(
            id: 's8',
            name: 'Pedikür',
            category: 'Bakım',
            price: 300,
            durationMinutes: 50),
      ],
    ),
  ];

  void updateProfile(UserProfile newProfile) {
    userProfile = newProfile;
    _saveData();
    notifyListeners();
  }

  void addToCart(
      Hairdresser hairdresser, Service service, DateTime date, String time) {
    cartItems.add(CartItem(
        hairdresser: hairdresser, service: service, date: date, time: time));
    notifyListeners();
  }

  void removeFromCart(String id) {
    cartItems.removeWhere((item) => item.id == id);
    if (cartItems.isEmpty) {
      appliedDiscount = null;
      appliedCouponCode = null;
    }
    notifyListeners();
  }

  void applyCoupon(String code) {
    final campaign = campaigns.firstWhere(
      (c) => c.code == code,
      orElse: () => Campaign(
          id: '', title: '', description: '', code: '', discountAmount: 0),
    );

    if (campaign.code.isNotEmpty) {
      appliedDiscount = campaign.discountAmount;
      appliedCouponCode = code;
    } else {
      appliedDiscount = null;
      appliedCouponCode = null;
    }
    notifyListeners();
  }

  double get totalAmount {
    double total = cartItems.fold(0, (sum, item) => sum + item.service.price);
    if (appliedDiscount != null) {
      total -= appliedDiscount!;
    }
    return total < 0 ? 0 : total;
  }

  void confirmOrder() {
    for (var item in cartItems) {
      appointments.add(Appointment(
        id: const Uuid().v4(),
        hairdresser: item.hairdresser,
        service: item.service,
        date: item.date,
        time: item.time,
      ));
    }
    cartItems.clear();
    appliedDiscount = null;
    appliedCouponCode = null;
    notifyListeners();
  }

  void cancelAppointment(String id) {
    final index = appointments.indexWhere((app) => app.id == id);
    if (index != -1) {
      appointments[index] = Appointment(
        id: appointments[index].id,
        hairdresser: appointments[index].hairdresser,
        service: appointments[index].service,
        date: appointments[index].date,
        time: appointments[index].time,
        status: 'İptal Edildi',
      );
      notifyListeners();
    }
  }
}

// --- App Structure ---

class KuaforSepetiApp extends StatelessWidget {
  const KuaforSepetiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'KuaförSepeti',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFEA004B),
            primary: const Color(0xFFEA004B),
            secondary: const Color(0xFFF5F5F5),
          ),
          scaffoldBackgroundColor: const Color(0xFFF9F9F9),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            elevation: 0,
            centerTitle: true,
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            color: Colors.white,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFEA004B),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              textStyle:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const SearchScreen(),
    const CartScreen(),
    const OrdersScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Ana Sayfa'),
          NavigationDestination(
              icon: Icon(Icons.search_outlined),
              selectedIcon: Icon(Icons.search),
              label: 'Arama'),
          NavigationDestination(
              icon: Icon(Icons.shopping_cart_outlined),
              selectedIcon: Icon(Icons.shopping_cart),
              label: 'Sepetim'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Siparişler'),
          NavigationDestination(
              icon: Icon(Icons.person_outlined),
              selectedIcon: Icon(Icons.person),
              label: 'Profil'),
        ],
      ),
    );
  }
}

// --- Screens ---

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final categories = ['Tümü', 'Erkek', 'Kadın', 'Çocuk', 'Manikür'];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            title: Row(
              children: [
                const Icon(Icons.location_on,
                    color: Color(0xFFEA004B), size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    state.userProfile.address,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.normal),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kategoriler',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 8),
                          decoration: BoxDecoration(
                            color: index == 0
                                ? const Color(0xFFEA004B)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: index == 0
                                ? null
                                : Border.all(color: Colors.grey.shade300),
                          ),
                          child: Text(
                            categories[index],
                            style: TextStyle(
                              color: index == 0 ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Kuaförler',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final hairdresser = state.allHairdressers[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => HairdresserDetailScreen(
                                hairdresser: hairdresser)),
                      );
                    },
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          hairdresser.imageUrl.startsWith('http')
                              ? Image.network(
                                  hairdresser.imageUrl,
                                  height: 150,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                          height: 150,
                                          color: Colors.grey.shade200),
                                )
                              : Image.memory(
                                  base64Decode(hairdresser.imageUrl),
                                  height: 150,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                          height: 150,
                                          color: Colors.grey.shade200),
                                ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      hairdresser.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.star,
                                              color: Colors.white, size: 14),
                                          const SizedBox(width: 4),
                                          Text(
                                            hairdresser.rating.toString(),
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${hairdresser.district}, ${hairdresser.location}',
                                  style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: state.allHairdressers.length,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class HairdresserDetailScreen extends StatelessWidget {
  final Hairdresser hairdresser;
  const HairdresserDetailScreen({super.key, required this.hairdresser});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(hairdresser.name,
                  style: const TextStyle(
                      color: Colors.white,
                      shadows: [Shadow(blurRadius: 4, color: Colors.black)])),
              background: PageView.builder(
                itemCount: hairdresser.imageUrls.isNotEmpty
                    ? hairdresser.imageUrls.length
                    : 1,
                itemBuilder: (context, index) {
                  final url = hairdresser.imageUrls.isNotEmpty
                      ? hairdresser.imageUrls[index]
                      : hairdresser.imageUrl;
                  if (url.startsWith('http')) {
                    return Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(color: Colors.grey),
                    );
                  } else {
                    return Image.memory(
                      base64Decode(url),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(color: Colors.grey),
                    );
                  }
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: Colors.grey, size: 16),
                      const SizedBox(width: 4),
                      Text('${hairdresser.district}, ${hairdresser.location}',
                          style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Hizmetler',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ...hairdresser.services.map((service) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(service.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${service.durationMinutes} dk'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${service.price.toInt()} TL',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFEA004B))),
                              const SizedBox(width: 12),
                              FilledButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => DateSelectionScreen(
                                        hairdresser: hairdresser,
                                        service: service,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Randevu Al'),
                              ),
                            ],
                          ),
                        ),
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DateSelectionScreen extends StatefulWidget {
  final Hairdresser hairdresser;
  final Service service;
  const DateSelectionScreen(
      {super.key, required this.hairdresser, required this.service});

  @override
  State<DateSelectionScreen> createState() => _DateSelectionScreenState();
}

class _DateSelectionScreenState extends State<DateSelectionScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tarih Seçimi')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.service.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(widget.hairdresser.name,
                style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: CalendarDatePicker(
                initialDate: _selectedDate,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 30)),
                onDateChanged: (date) {
                  setState(() {
                    _selectedDate = date;
                  });
                },
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TimeSelectionScreen(
                        hairdresser: widget.hairdresser,
                        service: widget.service,
                        date: _selectedDate,
                      ),
                    ),
                  );
                },
                child: const Text('Devam Et'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TimeSelectionScreen extends StatefulWidget {
  final Hairdresser hairdresser;
  final Service service;
  final DateTime date;
  const TimeSelectionScreen(
      {super.key,
      required this.hairdresser,
      required this.service,
      required this.date});

  @override
  State<TimeSelectionScreen> createState() => _TimeSelectionScreenState();
}

class _TimeSelectionScreenState extends State<TimeSelectionScreen> {
  String? _selectedTime;
  final List<String> _timeSlots = [
    '09:00',
    '09:30',
    '10:00',
    '10:30',
    '11:00',
    '11:30',
    '12:00',
    '12:30',
    '13:00',
    '13:30',
    '14:00',
    '14:30',
    '15:00',
    '15:30',
    '16:00',
    '16:30',
    '17:00',
    '17:30',
    '18:00',
    '18:30',
    '19:00',
    '19:30'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saat Seçimi')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('d MMMM yyyy', 'tr_TR').format(widget.date),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Uygun bir saat dilimi seçin.'),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _timeSlots.length,
                itemBuilder: (context, index) {
                  final time = _timeSlots[index];
                  final isSelected = time == _selectedTime;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedTime = time;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color:
                            isSelected ? const Color(0xFFEA004B) : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFFEA004B)
                              : Colors.grey.shade300,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        time,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _selectedTime == null
                    ? null
                    : () {
                        Provider.of<AppState>(context, listen: false).addToCart(
                          widget.hairdresser,
                          widget.service,
                          widget.date,
                          _selectedTime!,
                        );
                        Navigator.popUntil(context, (route) => route.isFirst);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Hizmet sepete eklendi!'),
                              backgroundColor: Colors.green),
                        );
                      },
                child: const Text('Sepete Ekle'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _couponController = TextEditingController();

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);

    if (state.cartItems.isEmpty) {
      return const Center(
          child: Text('Sepetiniz boş',
              style: TextStyle(fontSize: 18, color: Colors.grey)));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Sepetim')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.cartItems.length,
              itemBuilder: (context, index) {
                final item = state.cartItems[index];
                return Dismissible(
                  key: ValueKey(item.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    state.removeFromCart(item.id);
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: item.hairdresser.imageUrl.startsWith('http')
                            ? Image.network(item.hairdresser.imageUrl,
                                width: 60, height: 60, fit: BoxFit.cover)
                            : Image.memory(
                                base64Decode(item.hairdresser.imageUrl),
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover),
                      ),
                      title: Text(item.hairdresser.name,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.service.name),
                          Text(
                            '${DateFormat('d MMM', 'tr_TR').format(item.date)} - ${item.time}',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                      trailing: Text(
                        '${item.service.price.toInt()} TL',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFEA004B),
                            fontSize: 16),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5))
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _couponController,
                        decoration: const InputDecoration(
                          hintText: 'Kupon Kodu',
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: () {
                        state.applyCoupon(_couponController.text);
                        if (state.appliedDiscount != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Kupon uygulandı!'),
                                  backgroundColor: Colors.green));
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Geçersiz kupon kodu'),
                                  backgroundColor: Colors.red));
                        }
                      },
                      style: FilledButton.styleFrom(
                          backgroundColor: Colors.black87),
                      child: const Text('Uygula'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (state.appliedDiscount != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('İndirim',
                            style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold)),
                        Text('-${state.appliedDiscount!.toInt()} TL',
                            style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Toplam Tutar',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('${state.totalAmount.toInt()} TL',
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFEA004B))),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Siparişi Onayla'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                  'Kayıtlı kartınızla ödeme alınacaktır:'),
                              const SizedBox(height: 8),
                              Text(state.userProfile.creditCardNumber,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 16),
                              Text('Toplam: ${state.totalAmount.toInt()} TL'),
                            ],
                          ),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('İptal')),
                            FilledButton(
                              onPressed: () {
                                state.confirmOrder();
                                Navigator.pop(context); // Close dialog
                                Navigator.popUntil(context,
                                    (route) => route.isFirst); // Go to home
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Siparişiniz başarıyla oluşturuldu!'),
                                      backgroundColor: Colors.green),
                                );
                              },
                              child: const Text('Öde ve Onayla'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text('Siparişi Onayla'),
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

class CampaignsScreen extends StatelessWidget {
  const CampaignsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Kampanyalar')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: state.campaigns.length,
        itemBuilder: (context, index) {
          final campaign = state.campaigns[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(campaign.title,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFEA004B))),
                  const SizedBox(height: 8),
                  Text(campaign.description),
                  const SizedBox(height: 16),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(campaign.code,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, letterSpacing: 1)),
                        InkWell(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Kupon kodu kopyalandı!')));
                          },
                          child: const Icon(Icons.copy,
                              size: 20, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      final base64String = base64Encode(bytes);
      if (!mounted) return;
      final state = Provider.of<AppState>(context, listen: false);
      final updatedUser = state.userProfile;
      updatedUser.profilePhotoUrl = base64String;
      state.updateProfile(updatedUser);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final user = state.userProfile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Stack(
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: const Color(0xFFEA004B),
                    backgroundImage: user.profilePhotoUrl.isNotEmpty
                        ? MemoryImage(base64Decode(user.profilePhotoUrl))
                        : null,
                    child: user.profilePhotoUrl.isEmpty
                        ? const Icon(Icons.person,
                            size: 50, color: Colors.white)
                        : null,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(blurRadius: 2, color: Colors.black26)
                      ],
                    ),
                    child: const Icon(Icons.camera_alt,
                        color: Color(0xFFEA004B), size: 20),
                  ),
                ),
              ],
            ),
          ).animate().scale(),
          const SizedBox(height: 16),
          Center(
            child: Text(
              '${user.name} ${user.surname}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ).animate().fadeIn(delay: 200.ms),
          Center(
            child: Text(
              user.email,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ).animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 32),
          _buildMenuItem(
            icon: Icons.history,
            title: 'Sipariş Geçmişi',
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const OrdersScreen()));
            },
          ),
          _buildMenuItem(
            icon: Icons.settings,
            title: 'Hesap Ayarları',
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const AccountSettingsScreen()));
            },
          ),
          _buildMenuItem(
            icon: Icons.star,
            title: 'KuaförümBurda Plus',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.local_offer,
            title: 'Promosyon Kodları',
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const PromotionCodesScreen()));
            },
          ),
          _buildMenuItem(
            icon: Icons.help_outline,
            title: 'Sık Sorulanlar',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.notifications_none,
            title: 'Bildirimler',
            onTap: () {},
          ),
          const SizedBox(height: 24),
          _buildActionButton(
            title: 'Hesabımı ve Bilgilerimi Sil',
            color: Colors.red,
            onTap: () {
              state.logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
          const SizedBox(height: 12),
          _buildActionButton(
            title: 'Çıkış Yap',
            color: Colors.red,
            onTap: () {
              state.logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
      {required IconData icon,
      required String title,
      required VoidCallback onTap}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFEA004B)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing:
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    ).animate().slideX(begin: 0.1, end: 0);
  }

  Widget _buildActionButton(
      {required String title,
      required Color color,
      required VoidCallback onTap}) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    ).animate().fadeIn();
  }
}

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Siparişlerim')),
      body: state.appointments.isEmpty
          ? const Center(child: Text('Henüz bir siparişiniz yok.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.appointments.length,
              itemBuilder: (context, index) {
                final appt = state.appointments[index];
                final isCanceled = appt.status == 'İptal Edildi';
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(appt.hairdresser.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: isCanceled
                                    ? Colors.red.shade100
                                    : Colors.green.shade100,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                appt.status,
                                style: TextStyle(
                                  color: isCanceled ? Colors.red : Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(appt.service.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        Text(
                            '${DateFormat('d MMMM yyyy', 'tr_TR').format(appt.date)} - ${appt.time}'),
                        const SizedBox(height: 16),
                        if (!isCanceled)
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () {
                                state.cancelAppointment(appt.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content:
                                            Text('Randevu iptal edildi.')));
                              },
                              style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  side: const BorderSide(color: Colors.red)),
                              child: const Text('İptal Et'),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
