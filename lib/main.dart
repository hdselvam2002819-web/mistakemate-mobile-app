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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  final authDataSource = AuthDataSource(FirebaseAuth.instance);

  final mistakeDataSource = MistakeDataSource(FirebaseFirestore.instance);

  final authRepository = AuthRepositoryImpl(authDataSource);

  final mistakeRepository = MistakeRepositoryImpl(mistakeDataSource);

  final authUseCases = AuthUseCases(authRepository);

  final mistakeUseCases = MistakeUseCases(mistakeRepository);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) {
            return AuthProvider(authUseCases);
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            return MistakeProvider(
              mistakeUseCases,
              RevisionUseCase(),
              ProgressUseCase(),
              context.read<AuthProvider>(),
            );
          },
        ),
      ],
      child: const MistakeMateApp(),
    ),
  );
}

class MistakeMateApp extends StatelessWidget {
  const MistakeMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MistakeMate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B4BC4)),
      ),
      home: const SetupScreen(),
    );
  }
}

class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final mistakeProvider = context.watch<MistakeProvider>();

    String message;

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
              Text(message),
              const SizedBox(height: 8),
              Text(
                'Mistake records: '
                '${mistakeProvider.mistakes.length}',
              ),
              if (authProvider.isLoggedIn) Text(mistakeProvider.syncStatus),
            ],
          ),
        ),
      ),
    );
  }
}
