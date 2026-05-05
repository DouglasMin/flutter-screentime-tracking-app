import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/limit.dart';
import '../../shared/providers/providers.dart';

final limitsProvider = FutureProvider<List<Limit>>((ref) async {
  final repo = ref.watch(limitRepositoryProvider);
  return repo.listAll();
});

typedef AddLimitFn = Future<void> Function(Limit limit);
typedef DeleteLimitFn = Future<void> Function(int id);

final addLimitProvider = Provider<AddLimitFn>((ref) {
  return (Limit l) async {
    await ref.read(limitRepositoryProvider).add(l);
    ref.invalidate(limitsProvider);
  };
});

final deleteLimitProvider = Provider<DeleteLimitFn>((ref) {
  return (int id) async {
    await ref.read(limitRepositoryProvider).delete(id);
    ref.invalidate(limitsProvider);
  };
});
