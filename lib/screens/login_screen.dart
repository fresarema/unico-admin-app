import 'package:flutter/material.dart';
import 'home_screen.dart'; 
import '../database/database_helper.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Tus controladores originales intactos
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _showBranchSelector = false;
  String? _selectedBranch;
  
  bool _isLoading = false;

  // Modificado para recibir email y mostrar las sucursales al ser exitoso
  Future<void> _procesarLogin(String email, String password) async {
    // Validar campos vacíos rápidamente antes de consultar al servidor
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, ingresa tus credenciales')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final authService = AuthService();
    // Llamada al servicio HTTP
    final loginExitoso = await authService.loginOnline(email, password);

    setState(() {
      _isLoading = false;
    });

    if (loginExitoso) {
      // Si el servidor dice OK, habilitamos el paso 2 (selector de sucursal)
      setState(() {
        _showBranchSelector = true;
      });
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error de credenciales o de conexión al servidor.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  final List<String> _branches = ['Sucursal Central', 'Bodega Norte', 'Bodega Sur'];

  void _loginAndNavigate() {
    if (_selectedBranch != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.inventory_2_rounded,
                    size: 64,
                    color: Color(0xFF008060), 
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Sistema UnicoAdmin',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2196F3), 
                    ),
                  ),
                  const SizedBox(height: 32),

                  // FORMULARIO DE USUARIO Y PASS
                  if (!_showBranchSelector) ...[
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Correo Electrónico',
                        prefixIcon: Icon(Icons.email),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: Icon(Icons.lock),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _isLoading 
                          ? null 
                          : () {
                              // AHORA SÍ usa tus controladores correctos
                              _procesarLogin(_emailController.text, _passwordController.text);
                            },
                      child: _isLoading 
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Ingresar'),
                    )
                  ],

                  // SELECCION DE SUCURSAL
                  if (_showBranchSelector) ...[
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Seleccionar Local/Bodega',
                        prefixIcon: Icon(Icons.location_on),
                        border: OutlineInputBorder(),
                      ),
                      value: _selectedBranch,
                      items: _branches.map((String branch) {
                        return DropdownMenuItem<String>(
                          value: branch,
                          child: Text(branch),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedBranch = newValue;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF008060),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: _selectedBranch != null ? _loginAndNavigate : null,
                      child: const Text('Confirmar e Iniciar', style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _showBranchSelector = false;
                          _selectedBranch = null;
                        });
                      },
                      child: const Text('Volver atrás'),
                    )
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}