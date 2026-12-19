import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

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

// Application entry point.
// Initialises Firebase and connects the Clean Architecture layers.
Future<void> main() async {
  // Initialises Flutter bindings before accessing native Firebase services.
  WidgetsFlutterBinding.ensureInitialized();

  // Establishes the Firebase connection before launching the application.
  await Firebase.initializeApp();

  // Data Layer: Creates data sources for authentication and Firestore.
  final authDataSource = AuthDataSource(FirebaseAuth.instance);

  final mistakeDataSource = MistakeDataSource(FirebaseFirestore.instance);

  // Data Layer: Creates repository implementations using the data sources.
  final authRepository = AuthRepositoryImpl(authDataSource);

  final mistakeRepository = MistakeRepositoryImpl(mistakeDataSource);

  // Domain Layer: Provides repository dependencies to the use cases.
  final authUseCases = AuthUseCases(authRepository);

  final mistakeUseCases = MistakeUseCases(mistakeRepository);

  // Presentation Layer: Makes application state available to child widgets.
  runApp(
    MultiProvider(
      providers: [
        // Manages authentication state and authentication operations.
        ChangeNotifierProvider(
          create: (context) {
            return AuthProvider(authUseCases);
          },
        ),

        // Manages mistake records, revision recommendations and progress.
        ChangeNotifierProvider(
          create: (context) {
            return MistakeProvider(
              mistakeUseCases,
              RevisionUseCase(),
              ProgressUseCase(),

              // Provides access to the current authentication state.
              context.read<AuthProvider>(),
            );
          },
        ),
      ],
      child: const MistakeMateApp(),
    ),
  );
}

// Root widget containing the application's main configuration.
class MistakeMateApp extends StatelessWidget {
  const MistakeMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MistakeMate',
      debugShowCheckedModeBanner: false,

      // Applies Material Design 3 and the application's primary colour.
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B4BC4)),
      ),

      // Temporary screen used to verify the application setup.
      home: const SetupScreen(),
    );
  }
}

// Temporary development screen used to verify Provider integration,
// authentication state and mistake record availability.
class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Observes provider changes so the screen rebuilds automatically.
    final authProvider = context.watch<AuthProvider>();
    final mistakeProvider = context.watch<MistakeProvider>();

    String message;

    // Determines the message according to the current authentication state.
    if (authProvider.isLoading) {
      message = 'Checking authentication...';
    } else if (authProvider.errorMessage != null) {
      message = authProvider.errorMessage!;
    } else if (authProvider.isLoggedIn) {
      message = 'Signed in successfully';
    } else {
      message = 'No user signed in';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('MistakeMate')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.school_outlined,
                size: 64,
                color: Color(0xFF5B4BC4),
              ),
              const SizedBox(height: 16),
              const Text(
                'MistakeMate',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Provider setup screen'),
              const SizedBox(height: 24),

              // Displays the current authentication state.
              Text(message),
              const SizedBox(height: 8),

              // Displays the number of currently available mistake records.
              Text(
                'Mistake records: '
                '${mistakeProvider.mistakes.length}',
              ),

              // Displays synchronisation information for authenticated users.
              if (authProvider.isLoggedIn) Text(mistakeProvider.syncStatus),
            ],
          ),
        ),
      ),
    );
  }
}
