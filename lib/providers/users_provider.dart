import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import 'api_provider.dart';

final usersProvider =
    AsyncNotifierProvider<UsersNotifier, List<User>>(UsersNotifier.new);

class UsersNotifier extends AsyncNotifier<List<User>> {
  @override
  Future<List<User>> build() => ref.read(apiServiceProvider).getUsers();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
        () => ref.read(apiServiceProvider).getUsers());
  }

  Future<void> add(String name, {bool isAdmin = false}) async {
    final user = await ref
        .read(apiServiceProvider)
        .createUser(name, isAdmin: isAdmin);
    final current = state.value ?? [];
    state = AsyncData([...current, user]);
  }

  Future<void> edit(int id, String name, {required bool isAdmin}) async {
    final updated = await ref
        .read(apiServiceProvider)
        .updateUser(id, name, isAdmin: isAdmin);
    final current = state.value ?? [];
    state = AsyncData(
        current.map((u) => u.id == id ? updated : u).toList());
  }

  Future<void> remove(int id) async {
    await ref.read(apiServiceProvider).deleteUser(id);
    final current = state.value ?? [];
    state = AsyncData(current.where((u) => u.id != id).toList());
  }
}
