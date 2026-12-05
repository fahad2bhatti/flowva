/// Validators — form field validation helpers.
///
/// Every method returns `null` when the value is valid, or a
/// user-friendly error message String when it is not, so they can be
/// used directly as a TextFormField `validator:`.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _usernameRegex = RegExp(r'^[A-Za-z0-9._]+$');

  // GroupRepository generates 6-character codes from A–Z / 0–9.
  static final RegExp _inviteCodeRegex = RegExp(r'^[A-Za-z0-9]{6}$');

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    if (value.trim().length > 50) {
      return 'Name must be at most 50 characters';
    }
    return null;
  }

  static String? validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username is required';
    }
    final username = value.trim();
    if (username.length < 3) {
      return 'Username must be at least 3 characters';
    }
    if (username.length > 20) {
      return 'Username must be at most 20 characters';
    }
    if (!_usernameRegex.hasMatch(username)) {
      return 'Username can only contain letters, numbers, dots and underscores';
    }
    return null;
  }

  static String? validateGroupName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Group name is required';
    }
    if (value.trim().length < 3) {
      return 'Group name must be at least 3 characters';
    }
    if (value.trim().length > 50) {
      return 'Group name must be at most 50 characters';
    }
    return null;
  }

  static String? validateTaskTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Task title is required';
    }
    if (value.trim().length > 100) {
      return 'Task title must be at most 100 characters';
    }
    return null;
  }

  static String? validateBio(String? value) {
    // Bio is optional — only its length is checked.
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    if (value.trim().length > 150) {
      return 'Bio must be at most 150 characters';
    }
    return null;
  }

  static String? validateUrl(String? value) {
    // URL is optional in the forms that use it.
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return 'Please enter a valid URL';
    }
    return null;
  }

  static String? validateInviteCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Invite code is required';
    }
    if (!_inviteCodeRegex.hasMatch(value.trim())) {
      return 'Invite code must be 6 letters or numbers';
    }
    return null;
  }
}
