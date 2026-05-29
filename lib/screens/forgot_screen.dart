import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() =>
      _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {

  final emailController = TextEditingController();
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final supabase = Supabase.instance.client;

    return Scaffold(
      backgroundColor: const Color(0xFFFF4D5A),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              25,
              20,
              25,
              MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Column(
              children: [

                /// 🔒 ICONO
                Container(
                  width: size.width * 0.28,
                  height: size.width * 0.28,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lock_reset,
                    size: size.width * 0.12,
                    color: const Color(0xFFFF4D5A),
                  ),
                ),

                SizedBox(height: size.height * 0.04),

                /// TEXTO
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        "Recuperar contraseña",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Introduce tu correo y te enviaremos un enlace.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: size.height * 0.03),

                /// 📧 EMAIL
                TextField(
                  controller: emailController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Email",
                    hintStyle:
                        const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.3),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                SizedBox(height: size.height * 0.03),

                /// 🔘 BOTÓN
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () async {
                            final email =
                                emailController.text.trim();

                            if (email.isEmpty ||
                                !email.contains("@")) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content:
                                      Text("Correo inválido"),
                                ),
                              );
                              return;
                            }

                            setState(() => isLoading = true);

                            try {
                              await supabase.auth
                                  .resetPasswordForEmail(
                                email,
                                redirectTo:
                                    'hogarya://reset-password',
                              );
                            } catch (_) {}

                            /// 🔐 MENSAJE SEGURO
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Si el correo existe, recibirás un enlace",
                                ),
                              ),
                            );

                            setState(() => isLoading = false);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlue,
                      padding: const EdgeInsets.symmetric(
                          vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(20),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child:
                                CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text("Enviar enlace"),
                  ),
                ),

                const SizedBox(height: 20),

                /// 🔙 BACK
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Text(
                    "Volver al login",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}