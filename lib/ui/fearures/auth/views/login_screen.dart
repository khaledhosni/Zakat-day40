
import 'package:material_ui/material_ui.dart';

import '../viewmodels/auth_viewmodel.dart';

class LoginScreen extends StatefulWidget {

  final AuthViewModel viewModel;

  const LoginScreen({
    super.key,
    required this.viewModel,
  });

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final formKey = GlobalKey<FormState>();

  final usernameController =
  TextEditingController(text: "emilys");

  final passwordController =
  TextEditingController(text: "emilyspass");

  bool obscurePassword = true;

  Future<void> login() async {

    if (!formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    await widget.viewModel.login(
      usernameController.text.trim(),
      passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: SafeArea(

        child: Center(

          child: SingleChildScrollView(

            padding: const EdgeInsets.all(24),

            child: ConstrainedBox(

              constraints: const BoxConstraints(
                maxWidth: 450,
              ),

              child: Form(

                key: formKey,

                child: Column(

                  children: [

                    Container(

                      width: 90,
                      height: 90,

                      decoration: BoxDecoration(
                        color: const Color(0xff166534),
                        borderRadius:
                        BorderRadius.circular(24),
                      ),

                      child: const Icon(
                        Icons.restaurant_menu,
                        size: 48,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "Recipe Hub",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff166534),
                      ),
                    ),

                    const Text(
                      "Welcome back!",
                      style: TextStyle(fontSize: 24),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      "Sign in to discover delicious recipes",
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 32),

                    // Username

                    TextFormField(

                      controller: usernameController,

                      decoration: const InputDecoration(
                        labelText: "Username",
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),

                      validator: (value) {

                        if (value == null ||
                            value.trim().isEmpty) {
                          return "Username is required";
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Password

                    TextFormField(

                      controller: passwordController,

                      obscureText: obscurePassword,

                      decoration: InputDecoration(

                        labelText: "Password",

                        prefixIcon:
                        const Icon(Icons.lock_outline),

                        border:
                        const OutlineInputBorder(),

                        suffixIcon: IconButton(

                          onPressed: () {

                            setState(() {
                              obscurePassword =
                              !obscurePassword;
                            });
                          },

                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                        ),
                      ),

                      validator: (value) {

                        if (value == null ||
                            value.isEmpty) {
                          return "Password is required";
                        }

                        return null;
                      },

                      onFieldSubmitted: (_) {

                        if (!widget.viewModel.isLoading) {
                          login();
                        }
                      },
                    ),

                    const SizedBox(height: 20),

                    // Reactive Login Button

                    ListenableBuilder(

                      listenable: widget.viewModel,

                      builder: (context, child) {

                        final vm = widget.viewModel;

                        return Column(

                          children: [

                            if (vm.error != null)

                              Container(

                                width: double.infinity,

                                margin: const EdgeInsets.only(
                                  bottom: 16,
                                ),

                                padding:
                                const EdgeInsets.all(12),

                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius:
                                  BorderRadius.circular(8),
                                ),

                                child: Text(
                                  vm.error!,
                                  style: const TextStyle(
                                    color: Colors.red,
                                  ),
                                ),
                              ),

                            SizedBox(

                              width: double.infinity,
                              height: 54,

                              child: FilledButton(

                                onPressed:
                                vm.isLoading ? null : login,

                                child: vm.isLoading

                                    ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child:
                                  CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )

                                    : const Text(
                                  "Sign In",
                                  style: TextStyle(
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      "Demo: emilys / emilyspass",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {

    usernameController.dispose();

    passwordController.dispose();

    super.dispose();
  }
}
