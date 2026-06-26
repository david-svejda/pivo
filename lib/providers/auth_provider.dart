import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';

class _CurrentUserNotifier extends Notifier<User?> {
  @override
  User? build() => null;

  void setUser(User? user) => state = user;
}

final currentUserProvider =
    NotifierProvider<_CurrentUserNotifier, User?>(_CurrentUserNotifier.new);
