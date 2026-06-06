import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:therap_app/models/user_model.dart';
import 'package:therap_app/services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  test('User Creation Test', () async {
    final authService = AuthService();
    final uniqueEmail = 'test_${DateTime.now().millisecondsSinceEpoch}@example.com';
    
    print('Creating user with email: $uniqueEmail');
    
    try {
      final user = await authService.signup(
        email: uniqueEmail,
        password: 'password123',
        fullName: 'Test User',
        role: 'patient',
      );
      
      print('User created: ${user.id}');
      
      // Wait for Firestore to potentially sync
      await Future.delayed(const Duration(seconds: 2));
      
      final fetchedUser = await authService.getUserProfile(user.id);
      
      if (fetchedUser != null) {
        print('Fetched User FullName: ${fetchedUser.fullName}');
        if (fetchedUser.fullName == 'Test User') {
          print('SUCCESS: User name saved correctly.');
        } else {
          print('FAILURE: User name is "${fetchedUser.fullName}" instead of "Test User".');
        }
      } else {
        print('FAILURE: User profile not found in Firestore.');
      }
      
    } catch (e) {
      print('ERROR: $e');
    }
  });
}
