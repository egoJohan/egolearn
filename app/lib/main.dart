import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'firebase_options.dart';

/// Application entry point.
///
/// Initializes Firebase and sets up emulator connections for debug mode.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Emulators disabled - using production Firebase
  // if (kDebugMode) {
  //   await _connectToEmulators();
  // }

  runApp(
    const ProviderScope(
      child: EgopediaApp(),
    ),
  );
}

/// Connects to local Firebase emulators for development.
Future<void> _connectToEmulators() async {
  const localhost = 'localhost';

  await FirebaseAuth.instance.useAuthEmulator(localhost, 9099);
  FirebaseFirestore.instance.useFirestoreEmulator(localhost, 8080);
  FirebaseStorage.instance.useStorageEmulator(localhost, 9199);

  debugPrint('Connected to Firebase emulators');
}
