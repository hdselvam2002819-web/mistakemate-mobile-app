import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';

import 'data/datasources/auth_data_source.dart';
import 'data/datasources/mistake_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/mistake_repository_impl.dart';

import 'domain/usecases/auth_use_cases.dart';
import 'domain/usecases/mistake_use_cases.dart';
import 'domain/usecases/revision_use_case.dart';
import 'domain/usecases/progress_use_case.dart';

import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/mistake_provider.dart';
import 'presentation/screens/auth_gate.dart';

// Application entry point.
// Initialises Firebase and connects the Clean Architecture layers.
Future<void> main() async {
  // Initialises Flutter bindings before accessing native Firebase services.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialises Firebase before launching the application.
  await Firebase.initializeApp();

  // Data Layer: Creates Firebase data sources.
  final authDataSource = AuthDataSource(FirebaseAuth.instance);

  final mistakeDataSource = MistakeDataSource(FirebaseFirestore.instance);

  // Data Layer: Creates repository implementations.
  final authRepository = AuthRepositoryImpl(authDataSource);

  final mistakeRepository = MistakeRepositoryImpl(mistakeDataSource);

  // Domain Layer: Supplies repository dependencies to the use cases.
  final authUseCases = AuthUseCases(authRepository);

  final mistakeUseCases = MistakeUseCases(mistakeRepository);

  // Presentation Layer: Makes providers available to the widget tree.
  runApp(
    MultiProvider(
      providers: [
        // Manages authentication operations and interface state.
        ChangeNotifierProvider(
          create: (context) {
            return AuthProvider(authUseCases);
          },
        ),

        // Manages mistake records, revision and learning progress.
        ChangeNotifierProvider(
          create: (context) {
            return MistakeProvider(
              mistakeUseCases,
              RevisionUseCase(),
              ProgressUseCase(),

              // Supplies authentication state to the mistake provider.
              context.read<AuthProvider>(),
            );
          },
        ),
      ],

      child: const MistakeMateApp(),
    ),
  );
}

// Root widget containing the main application configuration.
class MistakeMateApp extends StatelessWidget {
  const MistakeMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MistakeMate',
      debugShowCheckedModeBanner: false,

      // Applies the reusable application theme.
      theme: AppTheme.lightTheme(),

      // Selects the interface according to the authentication state.
      home: const AuthGate(),
    );
  }
}
