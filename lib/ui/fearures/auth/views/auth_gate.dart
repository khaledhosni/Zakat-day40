import 'package:day37/ui/fearures/reciepes/views/recipe_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../viewmodels/auth_viewmodel.dart';
import 'login_screen.dart';


class AuthGate extends StatelessWidget {

  final AuthViewModel viewModel;

  const AuthGate({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {

    return ListenableBuilder(

      listenable: viewModel,

      builder: (context, child) {

        switch (viewModel.status) {

          case AuthStatus.initial:

            return const SplashScreen();

          case AuthStatus.loading:

            if (viewModel.user == null) {

              return LoginScreen(
                viewModel: viewModel,
              );
            }

            return const SplashScreen();

          case AuthStatus.authenticated:

            return RecipesScreen(
              authViewModel: viewModel,
            );

          case AuthStatus.unauthenticated:

            return LoginScreen(
              viewModel: viewModel,
            );

          case AuthStatus.sessionError:

            return Scaffold(

              body: Center(

                child: Padding(

                  padding: const EdgeInsets.all(24),

                  child: Column(

                    mainAxisSize: MainAxisSize.min,

                    children: [

                      const Icon(
                        Icons.cloud_off,
                        size: 70,
                        color: Colors.grey,
                      ),

                      const SizedBox(height: 16),

                      Text(
                        viewModel.error ??
                            "Unable to restore session",
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 16),

                      FilledButton(
                        onPressed: viewModel.restoreSession,
                        child: const Text("Try Again"),
                      ),

                      TextButton(
                        onPressed: viewModel.logout,
                        child: const Text("Logout"),
                      ),
                    ],
                  ),
                ),
              ),
            );
        }
      },
    );
  }
}

class SplashScreen extends StatelessWidget {

  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return const Scaffold(

      body: Center(

        child: Column(

          mainAxisSize: MainAxisSize.min,

          children: [

            Icon(
              Icons.restaurant_menu,
              size: 80,
              color: Colors.green,
            ),

            SizedBox(height: 24),

            Text(
              "Recipe Hub",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 24),

            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}