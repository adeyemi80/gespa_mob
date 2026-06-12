import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Auth
import '../../features/auth/presentation/pages/login_page.dart';

// Dashboard admin
import '../../features/dashboard/presentation/pages/dashboard_page.dart';

// Utilisateurs
import '../../features/utilisateurs/presentation/pages/utilisateurs_page.dart';

// Parent dashboard
import '../../features/parent/presentation/pages/parent_dashboard_page.dart';

// Screens parent (nouveaux)
import '../../features/enfants/mes_enfants_screen.dart';
import '../../features/notes/notes_screen.dart';
import '../../features/bulletins/bulletins_screen.dart';
import '../../features/paiements/paiements_screen.dart';
import '../../features/profil/profil_screen.dart';

/*
|--------------------------------------------------------------------------
| STORAGE (remplacement SharedPreferences → flutter_secure_storage)
|--------------------------------------------------------------------------
*/
const _storage = FlutterSecureStorage();

/*
|--------------------------------------------------------------------------
| ROUTER
|--------------------------------------------------------------------------
*/
final appRouter = GoRouter(
  initialLocation: '/login',

  /*
  |--------------------------------------------------------------------------
  | REDIRECT GLOBAL (protection des routes)
  |--------------------------------------------------------------------------
  */
  redirect: (context, state) async {
    final token    = await _storage.read(key: 'auth_token');
    final location = state.matchedLocation;

    final isLogin         = location == '/login';
    final isPublic        = isLogin;

    if (token == null && !isPublic) return '/login';
    if (token != null && isLogin)   return '/parent-dashboard';

    return null;
  },

  routes: [

    /*
    |--------------------------------------------------------------------------
    | AUTH
    |--------------------------------------------------------------------------
    */
    GoRoute(
      path: '/login',
      builder: (_, __) => const LoginPage(),
    ),

    /*
    |--------------------------------------------------------------------------
    | DASHBOARD ADMIN
    |--------------------------------------------------------------------------
    */
    GoRoute(
      path: '/dashboard',
      builder: (_, __) => const DashboardPage(),
    ),

    /*
    |--------------------------------------------------------------------------
    | UTILISATEURS
    |--------------------------------------------------------------------------
    */
    GoRoute(
      path: '/utilisateurs',
      builder: (_, __) => const UtilisateursPage(),
    ),

    /*
    |--------------------------------------------------------------------------
    | PARENT DASHBOARD (shell)
    |--------------------------------------------------------------------------
    */
    GoRoute(
      path: '/parent-dashboard',
      builder: (_, __) => const ParentDashboardPage(),

      routes: [

        /*
        |----------------------------------------------------------------------
        | MES ENFANTS
        | /parent-dashboard/mes-enfants/:parenId
        |----------------------------------------------------------------------
        */
        GoRoute(
          path: 'mes-enfants/:parenId',
          builder: (_, state) {
            final parenId = int.parse(
              state.pathParameters['parenId'] ?? '0',
            );
            return MesEnfantsScreen(parenId: parenId);
          },
        ),

        /*
        |----------------------------------------------------------------------
        | NOTES
        | /parent-dashboard/notes/:inscriptionId
        |----------------------------------------------------------------------
        */
        GoRoute(
          path: 'notes/:inscriptionId',
          builder: (_, state) {
            final inscriptionId = int.parse(
              state.pathParameters['inscriptionId'] ?? '0',
            );
            return NotesScreen(inscriptionId: inscriptionId);
          },
        ),

        /*
        |----------------------------------------------------------------------
        | BULLETINS
        | /parent-dashboard/bulletins/:eleveId
        |----------------------------------------------------------------------
        */
        GoRoute(
          path: 'bulletins/:eleveId',
          builder: (_, state) {
            final eleveId = int.parse(
              state.pathParameters['eleveId'] ?? '0',
            );
            return BulletinsScreen(eleveId: eleveId);
          },
        ),

        /*
        |----------------------------------------------------------------------
        | PAIEMENTS
        | /parent-dashboard/paiements/:eleveId
        |----------------------------------------------------------------------
        */
        GoRoute(
          path: 'paiements/:eleveId',
          builder: (_, state) {
            final eleveId = int.parse(
              state.pathParameters['eleveId'] ?? '0',
            );
            return PaiementsScreen(eleveId: eleveId);
          },
        ),

        /*
        |----------------------------------------------------------------------
        | PROFIL
        | /parent-dashboard/profil/:parenId
        |----------------------------------------------------------------------
        */
        GoRoute(
          path: 'profil/:parenId',
          builder: (_, state) {
            final parenId = int.parse(
              state.pathParameters['parenId'] ?? '0',
            );
            return ProfilScreen(parenId: parenId);
          },
        ),

        /*
        |----------------------------------------------------------------------
        | PARAMETRES (à implémenter)
        |----------------------------------------------------------------------
        */
        GoRoute(
          path: 'parametres',
          builder: (_, __) => const Scaffold(
            body: Center(child: Text('Paramètres')),
          ),
        ),
      ],
    ),

    /*
    |--------------------------------------------------------------------------
    | ROUTES ADMIN (à implémenter)
    |--------------------------------------------------------------------------
    */
    GoRoute(
      path: '/eleves',
      builder: (_, __) =>
          const Scaffold(body: Center(child: Text('Élèves'))),
    ),
    GoRoute(
      path: '/classes',
      builder: (_, __) =>
          const Scaffold(body: Center(child: Text('Classes'))),
    ),
    GoRoute(
      path: '/enseignants',
      builder: (_, __) =>
          const Scaffold(body: Center(child: Text('Enseignants'))),
    ),
    GoRoute(
      path: '/parents',
      builder: (_, __) =>
          const Scaffold(body: Center(child: Text('Parents'))),
    ),
    GoRoute(
      path: '/absences',
      builder: (_, __) =>
          const Scaffold(body: Center(child: Text('Absences'))),
    ),
  ],
);