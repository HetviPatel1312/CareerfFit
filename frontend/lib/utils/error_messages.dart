/// Utility class to convert technical error messages to user-friendly messages
class ErrorMessages {
  /// Converts a technical error message to a user-friendly one
  static String getUserFriendlyMessage(String? error) {
    if (error == null || error.isEmpty) {
      return 'Something went wrong. Please try again.';
    }

    final errorLower = error.toLowerCase();

    // Authentication errors - Check password errors FIRST before email errors
    if (errorLower.contains('incorrect password') || 
        errorLower.contains('password') && errorLower.contains('incorrect') ||
        errorLower.contains('bad credentials') && !errorLower.contains('email')) {
      return 'Incorrect password. Please try again.';
    }

    if (errorLower.contains('email not found') || 
        (errorLower.contains('not found') && errorLower.contains('email')) ||
        (errorLower.contains('user not found') && errorLower.contains('email'))) {
      return 'Email not found. Please check your email address.';
    }

    if (errorLower.contains('login failed') || errorLower.contains('signin')) {
      if (errorLower.contains('bad credentials') || errorLower.contains('invalid') || errorLower.contains('incorrect')) {
        // If it's a generic bad credentials, check if we can determine if it's password or email
        // Since we now have specific messages from backend, this should rarely be hit
        return 'Invalid email or password. Please check your credentials and try again.';
      }
      return 'Login failed. Please check your email and password.';
    }

    if (errorLower.contains('signup failed') || errorLower.contains('register')) {
      if (errorLower.contains('email') && errorLower.contains('already') || errorLower.contains('exists')) {
        return 'This email is already registered. Please use a different email or try logging in.';
      }
      if (errorLower.contains('validation') || errorLower.contains('invalid')) {
        return 'Please check your information and try again. Make sure all fields are filled correctly.';
      }
      return 'Registration failed. Please check your information and try again.';
    }

    // Network errors
    if (errorLower.contains('network error') || 
        errorLower.contains('clientexception') ||
        errorLower.contains('socketexception') ||
        errorLower.contains('failed host lookup') ||
        errorLower.contains('connection refused') ||
        errorLower.contains('cannot connect') ||
        errorLower.contains('unreachable')) {
      return 'Unable to connect to the server. For physical devices, please configure the backend URL in settings. Make sure your phone and computer are on the same Wi-Fi network.';
    }

    if (errorLower.contains('timeout') || errorLower.contains('timed out')) {
      return 'Request took too long. Please check your internet connection and try again.';
    }

    if (errorLower.contains('backend server is not reachable') || 
        errorLower.contains('server may be unreachable')) {
      return 'The server is not responding. Please ensure the backend server is running.';
    }

    // Authentication/Authorization errors
    if (errorLower.contains('not authenticated') || 
        errorLower.contains('authentication failed') ||
        errorLower.contains('please login again')) {
      return 'Your session has expired. Please log in again.';
    }

    if (errorLower.contains('access denied') || errorLower.contains('unauthorized')) {
      return 'You do not have permission to perform this action.';
    }

    // Validation errors - Password errors checked first (already handled above for auth)
    if (errorLower.contains('password')) {
      if (errorLower.contains('required') || errorLower.contains('empty')) {
        return 'Please enter your password.';
      }
      if (errorLower.contains('short') || errorLower.contains('length')) {
        return 'Password must be at least 6 characters long.';
      }
      if (errorLower.contains('invalid') || errorLower.contains('incorrect')) {
        return 'Incorrect password. Please try again.';
      }
      if (errorLower.contains('current')) {
        return 'Current password is incorrect. Please try again.';
      }
    }

    // Email validation errors (only if not already handled as authentication error)
    if (errorLower.contains('email')) {
      if (errorLower.contains('required') || errorLower.contains('empty')) {
        return 'Please enter your email address.';
      }
      if (errorLower.contains('invalid') || errorLower.contains('format')) {
        return 'Please enter a valid email address.';
      }
      if (errorLower.contains('already') || errorLower.contains('exists') || errorLower.contains('in use')) {
        return 'This email is already registered. Please use a different email.';
      }
      // Only show "check email" if it's not a password error
      if (errorLower.contains('not found') && !errorLower.contains('password')) {
        return 'Email not found. Please check your email address.';
      }
    }

    if (errorLower.contains('first name') || errorLower.contains('firstname')) {
      if (errorLower.contains('required') || errorLower.contains('empty')) {
        return 'Please enter your first name.';
      }
    }

    if (errorLower.contains('last name') || errorLower.contains('lastname')) {
      if (errorLower.contains('required') || errorLower.contains('empty')) {
        return 'Please enter your last name.';
      }
    }

    // Profile update errors
    if (errorLower.contains('update profile') || errorLower.contains('profile update')) {
      if (errorLower.contains('failed')) {
        return 'Failed to update profile. Please check your information and try again.';
      }
      return 'Unable to update profile. Please try again.';
    }

    if (errorLower.contains('change password') || errorLower.contains('password change')) {
      if (errorLower.contains('failed')) {
        return 'Failed to change password. Please check your current password and try again.';
      }
      return 'Unable to change password. Please try again.';
    }

    // Server errors
    if (errorLower.contains('server error') || errorLower.contains('500')) {
      return 'Server error occurred. Please try again later.';
    }

    if (errorLower.contains('bad request') || errorLower.contains('400')) {
      return 'Invalid request. Please check your input and try again.';
    }

    if (errorLower.contains('not found') || errorLower.contains('404')) {
      return 'The requested resource was not found.';
    }

    // Questionnaire errors
    if (errorLower.contains('questionnaire')) {
      if (errorLower.contains('submission failed')) {
        return 'Failed to submit questionnaire. Please try again.';
      }
      return 'An error occurred with the questionnaire. Please try again.';
    }

    // Career errors
    if (errorLower.contains('career')) {
      if (errorLower.contains('failed to get') || errorLower.contains('loading')) {
        return 'Unable to load career information. Please try again.';
      }
      if (errorLower.contains('add') || errorLower.contains('save')) {
        return 'Unable to save career. Please try again.';
      }
      return 'An error occurred with career information. Please try again.';
    }

    // Generic error patterns
    if (errorLower.contains('exception:')) {
      // Remove "Exception: " prefix
      final cleanError = error.replaceFirst(RegExp(r'^exception:\s*', caseSensitive: false), '');
      return getUserFriendlyMessage(cleanError);
    }

    // If no specific pattern matches, return a cleaned version of the error
    // Remove technical prefixes
    String cleaned = error;
    cleaned = cleaned.replaceFirst(RegExp(r'^exception:\s*', caseSensitive: false), '');
    cleaned = cleaned.replaceFirst(RegExp(r'^error:\s*', caseSensitive: false), '');
    cleaned = cleaned.trim();

    // If the cleaned error is still technical, return a generic message
    if (cleaned.contains('http') || 
        cleaned.contains('statuscode') ||
        cleaned.contains('response') ||
        cleaned.contains('request') ||
        cleaned.contains('uri') ||
        cleaned.length > 200) {
      return 'An unexpected error occurred. Please try again.';
    }

    // Capitalize first letter
    if (cleaned.isNotEmpty) {
      cleaned = cleaned[0].toUpperCase() + cleaned.substring(1);
    }

    return cleaned;
  }

  /// Gets a title for the error dialog based on the error type
  static String getErrorTitle(String? error) {
    if (error == null || error.isEmpty) {
      return 'Error';
    }

    final errorLower = error.toLowerCase();

    if (errorLower.contains('login') || errorLower.contains('signin')) {
      return 'Login Failed';
    }

    if (errorLower.contains('signup') || errorLower.contains('register')) {
      return 'Registration Failed';
    }

    if (errorLower.contains('network') || errorLower.contains('connection')) {
      return 'Connection Error';
    }

    if (errorLower.contains('authentication') || errorLower.contains('session')) {
      return 'Authentication Error';
    }

    if (errorLower.contains('profile')) {
      return 'Update Failed';
    }

    if (errorLower.contains('password')) {
      return 'Password Error';
    }

    if (errorLower.contains('validation') || errorLower.contains('invalid')) {
      return 'Invalid Input';
    }

    return 'Error';
  }
}

