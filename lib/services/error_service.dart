import 'package:flutter/material.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class ErrorService {
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void show(String message, {bool isError = true}) {
    final state = scaffoldMessengerKey.currentState;
    if (state == null) {
      debugPrint('ErrorService: ScaffoldMessengerState is null. Cannot show snackbar: $message');
      return;
    }

    // Schedule the snackbar to be shown after the current build frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        state.hideCurrentSnackBar();
        state.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  isError ? Icons.error_outline : Icons.check_circle_outline,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(message)),
              ],
            ),
            backgroundColor: isError ? Colors.redAccent : Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 4),
            action: isError ? SnackBarAction(
              label: 'RETRY',
              textColor: Colors.white,
              onPressed: () {
                // This can be handled by the caller if they provide a callback,
                // but for now we just close the snackbar.
              },
            ) : null,
          ),
        );
      } catch (e) {
        debugPrint('ErrorService: Failed to show snackbar: $e');
      }
    });
  }

  static void handle(dynamic error, {String? context, StackTrace? stackTrace}) {
    // Log error to Crashlytics
    if (kReleaseMode) {
      FirebaseCrashlytics.instance.recordError(error, stackTrace, reason: context);
    }
    
    debugPrint('Error in $context: $error');
    if (stackTrace != null) {
      debugPrint(stackTrace.toString());
    }
    
    // Check if the error is specifically about ScaffoldMessenger not found
    if (error.toString().contains('ScaffoldMessenger widget not found') || 
        error.toString().contains('No ScaffoldMessenger widget found')) {
      return;
    }

    String userMessage = 'Something went wrong.';
    
    final errorStr = error.toString().toLowerCase();

    if (errorStr.contains('network') || errorStr.contains('socketexception') || errorStr.contains('failed host lookup')) {
      userMessage = 'Connection lost. Please check your internet.';
    } else if (errorStr.contains('permission-denied') || errorStr.contains('requires-recent-login')) {
      userMessage = 'You don\'t have permission. Please log in again.';
    } else if (errorStr.contains('user-not-found')) {
      userMessage = 'No user found with this email.';
    } else if (errorStr.contains('wrong-password')) {
      userMessage = 'Incorrect password.';
    } else if (errorStr.contains('email-already-in-use')) {
      userMessage = 'This email is already registered.';
    } else if (errorStr.contains('weak-password')) {
      userMessage = 'Password is too weak.';
    } else if (errorStr.contains('invalid-email')) {
      userMessage = 'Please enter a valid email address.';
    } else if (errorStr.contains('quota-exceeded')) {
      userMessage = 'Cloud storage limit reached. Please try later.';
    } else if (errorStr.contains('unavailable')) {
      userMessage = 'Service temporarily unavailable. Working offline.';
    } else if (errorStr.contains('operation-not-allowed')) {
      userMessage = 'This login method is currently disabled.';
    }
    
    show(userMessage);
  }
}
