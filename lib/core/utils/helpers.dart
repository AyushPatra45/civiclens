import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Utility helper functions for CivicLens
class Helpers {
  Helpers._();

  /// Format a DateTime to a readable string
  static String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  /// Format a DateTime to relative time (e.g., "2 hours ago")
  static String timeAgo(DateTime date) {
    return timeago.format(date, locale: 'en');
  }

  /// Format a large number to a readable string (e.g., 1.2M, 45K)
  static String formatNumber(num number) {
    if (number >= 10000000) {
      return '${(number / 10000000).toStringAsFixed(1)}Cr';
    } else if (number >= 100000) {
      return '${(number / 100000).toStringAsFixed(1)}L';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  /// Format currency in Indian format (₹)
  static String formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  /// Truncate text with ellipsis
  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  /// Get initials from a name
  static String getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  /// Get trust level label based on score
  static String getTrustLabel(double score) {
    if (score >= 80) return 'Highly Trusted';
    if (score >= 60) return 'Mostly Reliable';
    if (score >= 40) return 'Partially Reliable';
    if (score >= 20) return 'Questionable';
    return 'Unreliable';
  }

  /// Get bias label
  static String getBiasLabel(double biasScore) {
    if (biasScore <= -0.6) return 'Strong Left';
    if (biasScore <= -0.2) return 'Left-Leaning';
    if (biasScore <= 0.2) return 'Neutral';
    if (biasScore <= 0.6) return 'Right-Leaning';
    return 'Strong Right';
  }

  /// Capitalize first letter of each word
  static String capitalizeWords(String text) {
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
    }).join(' ');
  }

  /// Validate URL
  static bool isValidUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }
}
