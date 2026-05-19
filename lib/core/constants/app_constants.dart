/// App-wide constants for CivicLens
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'CivicLens';
  static const String appTagline = 'AI-Powered Political Transparency';
  static const String appVersion = '1.0.0';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String politiciansCollection = 'politicians';
  static const String newsCollection = 'news';
  static const String factChecksCollection = 'fact_checks';
  static const String bookmarksCollection = 'bookmarks';
  static const String reportsCollection = 'reports';
  static const String notificationsCollection = 'notifications';

  // Pagination
  static const int newsPageSize = 20;
  static const int politiciansPageSize = 15;
  static const int searchResultsLimit = 25;

  // Cache Duration
  static const Duration cacheDuration = Duration(hours: 1);
  static const Duration newsCacheDuration = Duration(minutes: 30);

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);

  // News Categories
  static const List<String> newsCategories = [
    'All',
    'Politics',
    'Economy',
    'Defense',
    'Education',
    'Healthcare',
    'Environment',
    'Technology',
    'Foreign Affairs',
    'Social Issues',
  ];

  // Indian States
  static const List<String> indianStates = [
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chhattisgarh',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Meghalaya',
    'Mizoram',
    'Nagaland',
    'Odisha',
    'Punjab',
    'Rajasthan',
    'Sikkim',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
    'Delhi',
    'Jammu & Kashmir',
    'Ladakh',
  ];

  // Major Political Parties
  static const List<String> politicalParties = [
    'BJP',
    'INC',
    'AAP',
    'TMC',
    'DMK',
    'SP',
    'BSP',
    'NCP',
    'Shiv Sena',
    'JD(U)',
    'RJD',
    'TDP',
    'YSR Congress',
    'BRS',
    'BJD',
    'CPI(M)',
    'CPI',
    'Independent',
    'Other',
  ];
}
