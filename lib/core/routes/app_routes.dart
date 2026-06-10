import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../features/marketplace/presentation/marketplace_screen.dart';
import '../../features/dashboard/presentation/admin_panel_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/workspace/presentation/workspace_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final user = FirebaseAuth.instance.currentUser;
    final isAuth = user != null;
    final isGoingToAuth = state.matchedLocation == '/login' ||
        state.matchedLocation == '/register';
    final isGoingToWorkspace = state.matchedLocation.startsWith('/workspace');
    final isGoingToAdmin = state.matchedLocation.startsWith('/admin');

    // Si intenta entrar al workspace o admin sin sesión → login
    if ((isGoingToWorkspace || isGoingToAdmin) && !isAuth) {
      return '/login';
    }

    // Si ya tiene sesión y va a login/register → workspace
    if (isAuth && isGoingToAuth) {
      return '/workspace';
    }

    return null;
  },
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const MarketplaceScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/workspace',
      builder: (context, state) => const WorkspaceScreen(),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminPanelScreen(),
    ),
  ],
);