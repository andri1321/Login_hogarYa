import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  final _formKey = GlobalKey<FormState>();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final cedulaController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  DateTime? selectedDate;

  /// 🔥 STATES
  bool isLoading = false;
  int failedAttempts = 0;
  DateTime? blockedUntil;

  /// 📅 PICK DATE
  Future<void> pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFFF4D5A),
      resizeToAvoidBottomInset: true,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              25,
              20,
              25,
              MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [

                  /// 👤 ICONO
                  Container(
                    width: size.width * 0.22,
                    height: size.width * 0.22,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person,
                      size: size.width * 0.12,
                      color: const Color(0xFFFF4D5A),
                    ),
                  ),

                  SizedBox(height: size.height * 0.025),

                  /// 📝 TITULO
                  Text(
                    "Crear Cuenta",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: size.width * 0.055,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: size.height * 0.04),

                  /// 🔤 FIRST NAME
                  buildInput(
                    firstNameController,
                    "Nombre",
                    validator: (value) =>
                        value!.isEmpty ? "Ingresa tu nombre" : null,
                  ),

                  const SizedBox(height: 15),

                  /// 🔤 LAST NAME
                  buildInput(
                    lastNameController,
                    "Apellido",
                    validator: (value) =>
                        value!.isEmpty ? "Ingresa tu apellido" : null,
                  ),

                  const SizedBox(height: 15),

                 /// 🪪 CÉDULA
                 buildInput(
                   cedulaController,
                   "Cédula",
                   keyboardType: TextInputType.number,
                   maxLength: 13, // ###-#######-#
                   validator: (value) {
                 
                     if (value == null || value.isEmpty) {
                       return "Ingresa tu cédula";
                     }
                 
                     /// 🔥 ELIMINAR GUIONES
                     final cleanCedula = value.replaceAll('-', '');
                 
                     /// 🔥 VALIDAR SOLO NÚMEROS
                     if (!RegExp(r'^[0-9]+$').hasMatch(cleanCedula)) {
                       return "Cédula inválida";
                     }
                 
                     /// 🔥 VALIDAR 11 DÍGITOS
                     if (cleanCedula.length != 11) {
                       return "La cédula debe tener 11 dígitos";
                     }
                 
                     return null;
                   },
                 ),

                  const SizedBox(height: 15),

                  /// 📧 EMAIL
                  buildInput(
                    emailController,
                    "Email",
                    validator: (value) {
                      if (value!.isEmpty) return "Ingresa tu email";
                      if (!value.contains("@")) return "Email inválido";
                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  /// 🔒 PASSWORD
                  buildInput(
                    passwordController,
                    "Contraseña",
                    isPassword: true,
                    validator: (value) {
                      if (value!.isEmpty) return "Ingresa tu contraseña";
                      if (value.length < 6) return "Mínimo 6 caracteres";
                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  /// 🔁 CONFIRM PASSWORD
                  buildInput(
                    confirmPasswordController,
                    "Confirmar contraseña",
                    isPassword: true,
                    validator: (value) {
                      if (value != passwordController.text) {
                        return "Las contraseñas no coinciden";
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 25),

                  /// 📅 FECHA
                  GestureDetector(
                    onTap: () => pickDate(context),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          selectedDate == null
                              ? "Seleccionar fecha de nacimiento"
                              : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: size.height * 0.04),

                  /// 🔘 BOTÓN REGISTER
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () async {

                              /// 🔥 BLOQUEO
                              if (blockedUntil != null &&
                                  DateTime.now().isBefore(blockedUntil!)) {
                                final seconds = blockedUntil!
                                    .difference(DateTime.now())
                                    .inSeconds;

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        "Demasiados intentos. Intenta en $seconds s"),
                                  ),
                                );
                                return;
                              }

                              if (!_formKey.currentState!.validate()) return;

                              if (selectedDate == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text("Selecciona tu fecha")),
                                );
                                return;
                              }

                              setState(() => isLoading = true);

                              try {
                                await supabase.auth.signUp(
                                email: emailController.text.trim(),
                                password: passwordController.text.trim(),
                                data: {
                                  'first_name':
                                      firstNameController.text.trim(),
                              
                                  'last_name':
                                      lastNameController.text.trim(),
                              
                                  'cedula':
                                      cedulaController.text.trim(),
                              
                                  'birth_date':
                                      selectedDate!.toIso8601String(),
                                },
                              );

                                /// 🔥 RESET INTENTOS
                                failedAttempts = 0;

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        "Revisa tu correo para confirmar tu cuenta"),
                                  ),
                                );

                              } on AuthException catch (e) {

                                failedAttempts++;

                                /// 🔥 BLOQUEO
                                if (failedAttempts >= 5) {
                                  blockedUntil = DateTime.now()
                                      .add(const Duration(seconds: 30));
                                }

                                String message = "Error inesperado";

                                if (e.message.contains("User already registered")) {
                                  message = "Este correo ya está registrado";
                                }

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(message)),
                                );

                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Error inesperado"),
                                  ),
                                );
                              }

                              setState(() => isLoading = false);
                            },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.lightBlue,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),

                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              "Registrarse",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 🔧 INPUT BUILDER
  Widget buildInput(
    TextEditingController controller,
    String hint, {
    bool isPassword = false,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      validator: validator,
      keyboardType: keyboardType,
      maxLength: maxLength,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.3),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}