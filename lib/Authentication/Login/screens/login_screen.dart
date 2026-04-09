import 'package:flutter/material.dart';
import 'package:hotel_management_system/Authentication/Login/Services/services.dart';
import 'package:hotel_management_system/Admin/Dashboard/screens/admin_dashboard_screen.dart';
import 'package:hotel_management_system/BookingManager/Dashboard/screens/booking_manager_dashboard_screen.dart';
import 'package:hotel_management_system/SalesExecutive/Dashboard/screens/sales_executive_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = const AuthService();

  LoginRole _selectedRole = LoginRole.admin;
  bool _showPassword = false;
  bool _rememberMe = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _authService.login(
        role: _selectedRole,
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) {
        return;
      }

      final String welcomeText = switch (result.role) {
        LoginRole.admin => 'Logged in as Admin',
        LoginRole.bookingManager => 'Logged in as Booking Manager',
        LoginRole.salesExecutive => 'Logged in as Sales Executive',
      };

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(welcomeText)),
      );

      final Widget dashboard = switch (result.role) {
        LoginRole.admin => const AdminDashboardScreen(),
        LoginRole.bookingManager => const BookingManagerDashboardScreen(),
        LoginRole.salesExecutive => const SalesExecutiveDashboardScreen(),
      };

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => dashboard),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Column(
                  children: <Widget>[
                    // 🔥 Logo
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/logo.png',
                        width: 70,
                        height: 70,
                        fit: BoxFit.contain,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // 🔥 App Title
                    const Text(
                      'Hotel Reservation Management System',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Sign In',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          const Text('Enter your credentials...'),
                          const SizedBox(height: 18),
                          DropdownButtonFormField<LoginRole>(
                            initialValue: _selectedRole,
                            decoration: const InputDecoration(
                              labelText: 'Role',
                              border: OutlineInputBorder(),
                            ),
                            items: const <DropdownMenuItem<LoginRole>>[
                              DropdownMenuItem<LoginRole>(
                                value: LoginRole.admin,
                                child: Text('Admin'),
                              ),
                              DropdownMenuItem<LoginRole>(
                                value: LoginRole.salesExecutive,
                                child: Text('Sales Executive'),
                              ),
                              DropdownMenuItem<LoginRole>(
                                value: LoginRole.bookingManager,
                                child: Text('Booking Manager'),
                              ),
                            ],
                            onChanged: (LoginRole? value) {
                              if (value == null) {
                                return;
                              }
                              setState(() {
                                _selectedRole = value;
                              });
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email Address',
                              border: OutlineInputBorder(),
                            ),
                            validator: (String? value) {
                              final String input = (value ?? '').trim();
                              if (input.isEmpty) {
                                return 'Email is required';
                              }
                              if (!input.contains('@')) {
                                return 'Enter a valid email';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: !_showPassword,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              border: const OutlineInputBorder(),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _showPassword = !_showPassword;
                                  });
                                },
                                icon: Icon(
                                  _showPassword ? Icons.visibility_off : Icons.visibility,
                                ),
                              ),
                            ),
                            validator: (String? value) {
                              if ((value ?? '').isEmpty) {
                                return 'Password is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 10),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Remember me'),
                            value: _rememberMe,
                            controlAffinity: ListTileControlAffinity.leading,
                            onChanged: (bool? value) {
                              setState(() {
                                _rememberMe = value ?? false;
                              });
                            },
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Text(_isLoading ? 'Signing in...' : 'Sign In'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('© 2026 HotelDesk. All rights reserved.'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
