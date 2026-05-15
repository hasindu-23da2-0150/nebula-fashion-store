import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/product_provider.dart';
import 'providers/order_provider.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/product_listing_screen.dart';
import 'screens/product_details_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/order_history_screen.dart';
import 'screens/profile_screen.dart';
import 'models/product_model.dart';
import 'utils/theme_constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await firebase_auth.FirebaseAuth.instance.setPersistence(
    firebase_auth.Persistence.LOCAL,
  );

  // Create providers before runApp so we can wire them together.
  final authProvider = AuthProvider();
  final cartProvider = CartProvider();

  // Register cart callbacks directly into AuthProvider.
  authProvider.registerCartCallbacks(
    onLogin: cartProvider.loadCartForUser, // called with uid when user logs in
    onLogout: cartProvider.onLogout, // called when user logs out
  );

  runApp(MyApp(authProvider: authProvider, cartProvider: cartProvider));
}

class MyApp extends StatelessWidget {
  final AuthProvider authProvider;
  final CartProvider cartProvider;

  const MyApp({
    super.key,
    required this.authProvider,
    required this.cartProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Use the pre-wired providers instead of creating new ones.
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: cartProvider),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Nebula Fashion Bug',
        theme: _buildTheme(),
        initialRoute: '/',
        onGenerateRoute: (settings) {
          if (settings.name == '/product-details') {
            final product = settings.arguments as Product?;
            if (product == null) {
              return MaterialPageRoute(
                builder: (_) => const Scaffold(
                  body: Center(child: Text("Product not found")),
                ),
              );
            }
            return MaterialPageRoute(
              builder: (_) => ProductDetailsScreen(product: product),
            );
          }
          if (settings.name == '/product-listing') {
            final category = settings.arguments as String? ?? 'All';
            return MaterialPageRoute(
              builder: (_) => ProductListingScreen(category: category),
            );
          }
          return null;
        },
        routes: {
          '/': (_) => const AuthWrapper(),
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/home': (_) => const HomeScreen(),
          '/cart': (_) => const CartScreen(),
          '/checkout': (_) => const CheckoutScreen(),
          '/order-history': (_) => const OrderHistoryScreen(),
          '/profile': (_) => const ProfileScreen(),
        },
      ),
    );
  }

  ThemeData _buildTheme() {
    final baseTheme = AppTheme.lightTheme;
    return baseTheme.copyWith(
      textTheme: GoogleFonts.poppinsTextTheme(baseTheme.textTheme),
    );
  }
}

/// AuthWrapper only handles UI routing — login/logout/cart loading state.
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return auth.user != null ? const HomeScreen() : const LoginScreen();
  }
}
