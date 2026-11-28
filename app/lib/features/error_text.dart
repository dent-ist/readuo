import '../circle/circle_repository.dart';
import '../circle/photo_repository.dart';
import '../circle/review_repository.dart';
import '../friends/friend_repository.dart';
import '../library/book_repository.dart';
import '../library/shelf_repository.dart';
import '../moderation/moderation_repository.dart';
import '../offline/offline_library_controller.dart';
import '../onboarding/onboarding_repository.dart';
import '../profile/profile_repository.dart';

/// Reader-safe text for an error. Known failures carry a reader-facing
/// message; anything else (platform or Firebase exceptions) is replaced by
/// [fallback] so raw exception text is never shown.
String userMessage(
  Object error, {
  String fallback = 'Something went wrong. Please try again.',
}) => switch (error) {
  CircleFailure(:final message) ||
  CirclePhotoFailure(:final message) ||
  ReviewFailure(:final message) ||
  FriendFailure(:final message) ||
  BookFailure(:final message) ||
  ShelfFailure(:final message) ||
  ModerationFailure(:final message) ||
  ProfileFailure(:final message) ||
  OnboardingFailure(:final message) => message,
  OfflineActionException() => error.toString(),
  _ => fallback,
};
