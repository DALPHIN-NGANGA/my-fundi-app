import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'package:my_fundi/core/providers/theme_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/signup_screen.dart';
import 'features/fundi/screens/edit_profile_screen.dart';
import 'features/fundi/screens/fundi_detail_screen.dart';
import 'features/jobs/screens/booking_screen.dart';
import 'package:my_fundi/features/reviews/screens/add_review_screen.dart';
import 'package:my_fundi/features/profile/screens/profile_screen.dart';
import 'package:my_fundi/features/profile/screens/edit_user_profile_screen.dart';
import 'features/onboarding/screens/onboarding_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/chat/screens/chat_list_screen.dart';
import 'features/chat/screens/chat_screen.dart';
import 'features/home/home_screen.dart';

import 'package:my_fundi/features/profile/screens/saved_fundis_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    final router = GoRouter(
      refreshListenable: authProvider,
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/signup',
          builder: (context, state) => const SignupScreen(),
        ),

        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
          routes: [
            GoRoute(
              path: 'edit',
              builder: (context, state) => const EditUserProfileScreen(),
            ),
            GoRoute(
              path: 'saved',
              builder: (context, state) => const SavedFundisScreen(),
            ),
          ],
        ),

        GoRoute(
          path: '/fundi/:id',
          builder: (context, state) =>
              FundiDetailScreen(fundiId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/fundi-profile/edit',
          builder: (context, state) => const EditProfileScreen(),
        ),
        GoRoute(
          path: '/chats',
          builder: (context, state) => const ChatListScreen(),
        ),
        GoRoute(
          path: '/chat/:id',
          builder: (context, state) =>
              ChatScreen(chatId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/book/:fundiId',
          builder: (context, state) =>
              BookingScreen(fundiId: state.pathParameters['fundiId']!),
        ),
        GoRoute(
          path: '/add-review/:fundiId',
          builder: (context, state) =>
              AddReviewScreen(fundiId: state.pathParameters['fundiId']!),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
      ],
      redirect: (context, state) async {
        final isLoggedIn = authProvider.user != null;
        final isAuthRoute =
            state.uri.toString() == '/login' ||
            state.uri.toString() == '/signup';
        final isOnboarding = state.uri.toString() == '/onboarding';

        final prefs = await SharedPreferences.getInstance();
        final onboardingComplete =
            prefs.getBool('onboarding_complete') ?? false;

        if (!onboardingComplete && !isOnboarding) return '/onboarding';
        if (!isLoggedIn && !isAuthRoute && !isOnboarding) return '/login';
        if (isLoggedIn && isAuthRoute) return '/';
        return null;
      },
    );

    return MaterialApp.router(
      title: 'My Fundi',
      theme: AppTheme.lightTheme, // Use light theme as base
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
