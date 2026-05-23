class AppConstants {
  static const String appName = 'GharKa';
  static const String subtitle = 'Ghar jaisa khana';

  // Storage Keys
  static const String keyIsDarkMode = 'is_dark_mode';
  static const String keyUserRole = 'user_role';
  static const String keyMessId = 'user_mess_id';

  // Firestore Collection Paths
  static const String collectionUsers = 'users';
  static const String collectionMesses = 'messes';
  static const String subCollectionMembers = 'members';
  static const String subCollectionAttendance = 'attendance';
  static const String subCollectionRecords = 'records';
  static const String subCollectionMenu = 'menu';
  static const String subCollectionRatings = 'ratings';
  static const String subCollectionLeaves = 'leaves';
  static const String subCollectionBills = 'bills';
  static const String subCollectionExtraRequests = 'extra_requests';

  // UI Colors Gradients (Deterministic avatar background gradients)
  static const List<List<double>> avatarGradients = [
    [0xFFF0B429, 0xFFF97316], // Amber to Orange
    [0xFF2563EB, 0xFF7C3AED], // Blue to Purple
    [0xFF10B981, 0xFF059669], // Green to Emerald
    [0xFFEF4444, 0xFFDC2626], // Red to Crimson
    [0xFFEC4899, 0xFFD946EF], // Pink to Fuchsia
    [0xFF06B6D4, 0xFF0891B2], // Cyan to Dark Cyan
    [0xFF8B5CF6, 0xFFEC4899], // Violet to Pink
    [0xFF6B7280, 0xFF4B5563], // Grey to Dark Grey
  ];
}
