import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart'; // Import MainScreen and AppState
import '../widgets/legal_consent_checkbox.dart';
import 'shop_register_screen.dart';
import 'shop_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Enum to track the current view state
  LoginView _currentView = LoginView.initial;

  // Login Controllers
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Register Controllers
  final _regNameController = TextEditingController();
  final _regSurnameController = TextEditingController();
  final _regAddressController = TextEditingController();
  final _regEmailController = TextEditingController();
  final _regPasswordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  bool _isLegalAccepted = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _regNameController.dispose();
    _regSurnameController.dispose();
    _regAddressController.dispose();
    _regEmailController.dispose();
    _regPasswordController.dispose();
    super.dispose();
  }

  void _resetToInitial() {
    setState(() {
      _currentView = LoginView.initial;
      _clearControllers();
      _isLegalAccepted = false;
    });
  }

  void _clearControllers() {
    _emailController.clear();
    _passwordController.clear();
    _regNameController.clear();
    _regSurnameController.clear();
    _regAddressController.clear();
    _regEmailController.clear();
    _regPasswordController.clear();
  }

  void _handleCustomerLogin() {
    if (_formKey.currentState!.validate()) {
      final success = Provider.of<AppState>(context, listen: false).login(
        _emailController.text,
        _passwordController.text,
      );

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('E-posta veya şifre hatalı.'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  void _handleShopLogin() {
    if (_formKey.currentState!.validate()) {
      final success = Provider.of<AppState>(context, listen: false).loginShop(
        _emailController.text,
        _passwordController.text,
      );

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ShopDashboardScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Dükkan bulunamadı veya şifre hatalı.'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  void _handleCustomerRegister() {
    if (_registerFormKey.currentState!.validate()) {
      if (!_isLegalAccepted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Lütfen yasal metinleri onaylayın.'),
              backgroundColor: Colors.red),
        );
        return;
      }

      final success = Provider.of<AppState>(context, listen: false).register(
        _regNameController.text,
        _regSurnameController.text,
        _regAddressController.text,
        _regEmailController.text,
        _regPasswordController.text,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Kayıt başarılı! Lütfen giriş yapın.'),
              backgroundColor: Colors.green),
        );
        setState(() {
          _currentView = LoginView.customerLogin;
          // Pre-fill email for convenience
          _emailController.text = _regEmailController.text;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Bu e-posta adresi zaten kayıtlı.'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo or Title
                const Icon(Icons.content_cut,
                    size: 64, color: Color(0xFFEA004B)),
                const SizedBox(height: 24),
                const Text(
                  'KuaförSepeti',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFEA004B),
                  ),
                ),
                const SizedBox(height: 48),

                // Dynamic Content based on state
                if (_currentView == LoginView.initial) ...[
                  _buildButton(
                    text: 'Dükkan Sahibiyim',
                    icon: Icons.store,
                    onPressed: () {
                      setState(() {
                        _currentView = LoginView.shopOwner;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildButton(
                    text: 'Müşteriyim',
                    icon: Icons.person,
                    onPressed: () {
                      setState(() {
                        _currentView = LoginView.customer;
                      });
                    },
                  ),
                ] else if (_currentView == LoginView.shopOwner) ...[
                  const Text(
                    'Dükkan Sahibi Girişi',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  _buildButton(
                    text: 'Giriş Yapmak İstiyorum',
                    icon: Icons.login,
                    onPressed: () {
                      setState(() {
                        _currentView = LoginView.shopLogin;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildButton(
                    text: 'Dükkan Kaydı Oluşturmak İstiyorum',
                    icon: Icons.app_registration,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const ShopRegisterScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  TextButton(
                    onPressed: _resetToInitial,
                    child: const Text('Geri Dön'),
                  ),
                ] else if (_currentView == LoginView.shopLogin) ...[
                  _buildLoginForm(isShop: true),
                ] else if (_currentView == LoginView.customer) ...[
                  const Text(
                    'Müşteri Girişi',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  _buildButton(
                    text: 'Giriş Yap',
                    icon: Icons.login,
                    onPressed: () {
                      setState(() {
                        _currentView = LoginView.customerLogin;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildButton(
                    text: 'Kayıt Ol',
                    icon: Icons.person_add,
                    onPressed: () {
                      setState(() {
                        _currentView = LoginView.customerRegister;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  TextButton(
                    onPressed: _resetToInitial,
                    child: const Text('Geri Dön'),
                  ),
                ] else if (_currentView == LoginView.customerLogin) ...[
                  _buildLoginForm(isShop: false),
                ] else if (_currentView == LoginView.customerRegister) ...[
                  _buildRegisterForm(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButton(
      {required String text,
      required IconData icon,
      required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(text),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildLoginForm({required bool isShop}) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Text(
            isShop ? 'Dükkan Girişi' : 'Müşteri Girişi',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'E-posta Adresi',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Lütfen e-posta adresinizi girin';
              }
              if (!value.contains('@')) {
                return 'Geçerli bir e-posta adresi girin';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            decoration: const InputDecoration(
              labelText: 'Şifre',
              prefixIcon: Icon(Icons.lock_outline),
            ),
            obscureText: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Lütfen şifrenizi girin';
              }
              if (value.length < 6) {
                return 'Şifre en az 6 karakter olmalıdır';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: isShop ? _handleShopLogin : _handleCustomerLogin,
              child: const Text('Giriş Yap'),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {
              setState(() {
                _currentView =
                    isShop ? LoginView.shopOwner : LoginView.customer;
              });
            },
            child: const Text('Geri Dön'),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm() {
    return Form(
      key: _registerFormKey,
      child: Column(
        children: [
          const Text(
            'Müşteri Kaydı',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _regNameController,
            decoration: const InputDecoration(
              labelText: 'Ad',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (value) =>
                value == null || value.isEmpty ? 'Lütfen adınızı girin' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _regSurnameController,
            decoration: const InputDecoration(
              labelText: 'Soyad',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (value) => value == null || value.isEmpty
                ? 'Lütfen soyadınızı girin'
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _regAddressController,
            decoration: const InputDecoration(
              labelText: 'Adres',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
            validator: (value) => value == null || value.isEmpty
                ? 'Lütfen adresinizi girin'
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _regEmailController,
            decoration: const InputDecoration(
              labelText: 'E-posta Adresi',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Lütfen e-posta adresinizi girin';
              }
              if (!value.contains('@')) {
                return 'Geçerli bir e-posta adresi girin';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _regPasswordController,
            decoration: const InputDecoration(
              labelText: 'Şifre',
              prefixIcon: Icon(Icons.lock_outline),
            ),
            obscureText: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Lütfen şifrenizi girin';
              }
              if (value.length < 6) {
                return 'Şifre en az 6 karakter olmalıdır';
              }
              return null;
            },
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
              onPressed: _isLegalAccepted ? _handleCustomerRegister : null,
              child: const Text('Kayıt Ol'),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {
              setState(() {
                _currentView = LoginView.customer;
              });
            },
            child: const Text('Geri Dön'),
          ),
        ],
      ),
    );
  }
}

enum LoginView {
  initial,
  shopOwner,
  shopLogin,
  customer,
  customerLogin,
  customerRegister,
}
