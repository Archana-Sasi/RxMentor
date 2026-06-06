
class AppExceptionHandler {
  static String handleError(dynamic e) {
    String message = 'An unexpected error occurred';
    final error = e.toString().toLowerCase();

    if (error.contains('network') || 
        error.contains('socket') || 
        error.contains('connection') || 
        error.contains('timeout') || 
        error.contains('unreachable') || 
        error.contains('offline')) {
      return 'No internet connection. Please check your network.';
    }

    if (error.contains('user-not-found')) {
      return 'No account found with this email.';
    }

    if (error.contains('wrong-password')) {
      return 'Incorrect password. Please try again.';
    }

    if (error.contains('email-already-in-use')) {
      return 'An account with this email already exists.';
    }

    if (error.contains('invalid-email')) {
      return 'Please enter a valid email address.';
    }

    if (error.contains('weak-password')) {
      return 'Password is too weak. Please choose a stronger password.';
    }

    if (error.contains('too-many-requests')) {
      return 'Too many attempts. Please try again later.';
    }
    
    if (error.contains('cancelled')) {
      return 'Operation cancelled.';
    }

    if (error.contains('requires-recent-login')) {
      return 'This operation requires recent authentication. Please log in again.';
    }

    // Default specific cleanup for Firebase Exceptions if message is still generic
    if (message == 'An unexpected error occurred' && e.toString().contains(']')) {
       // Try to extract the message part from "[firebase_auth/...] Some specific message"
       try {
         final parts = e.toString().split('] ');
         if (parts.length > 1) {
           return parts[1];
         }
       } catch (_) {}
    }

    return message;
  }
}
