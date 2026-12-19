

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  String result = 'Firebase connection test passed';

  try {
    // Generate temporary test credentials
    final email =
        'test${DateTime.now().millisecondsSinceEpoch}@example.com';

    final random = Random.secure();
    final password =
        'Mm!${List.generate(24, (_) => random.nextInt(10)).join()}';

    // Test 1: Register a temporary user
    final credential = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = credential.user!.uid;

    debugPrint('PASS: User registration');

    // Test 2: Sign out and sign in
    await auth.signOut();

    await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    debugPrint('PASS: User login');

    final mistake = firestore
        .collection('users')
        .doc(uid)
        .collection('mistakes')
        .doc('connection_test');

    // Test 3: Create
    await mistake.set({
      'subject': 'Mathematics',
      'topic': 'Algebra',
      'status': 'unresolved',
    });

    debugPrint('PASS: Create operation');

    // Test 4: Read from the server
    final document = await mistake.get(
      const GetOptions(source: Source.server),
    );

    if (document.data()?['subject'] != 'Mathematics') {
      throw Exception('Read verification failed');
    }

    debugPrint('PASS: Read operation');

    // Test 5: Update
    await mistake.update({
      'status': 'mastered',
    });

    final updated = await mistake.get(
      const GetOptions(source: Source.server),
    );

    if (updated.data()?['status'] != 'mastered') {
      throw Exception('Update verification failed');
    }

    debugPrint('PASS: Update operation');

    // Test 6: Delete
    await mistake.delete();

    final deleted = await mistake.get(
      const GetOptions(source: Source.server),
    );

    if (deleted.exists) {
      throw Exception('Delete verification failed');
    }

    debugPrint('PASS: Delete operation');

    // Remove the temporary test account
    await auth.currentUser!.delete();

    debugPrint('Temporary test account removed');
    debugPrint('ALL FIREBASE CONNECTION TESTS PASSED');
  } catch (error) {
    result = 'Firebase connection test failed';
    debugPrint('ERROR: $error');
  }

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Text(result),
        ),
      ),
    ),
  );
}
