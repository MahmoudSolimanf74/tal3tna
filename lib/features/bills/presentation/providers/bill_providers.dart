import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tal3etna/features/bills/data/models/bill_model.dart';
import 'package:tal3etna/shared/providers/repository_providers.dart';

final billsProvider = StreamProvider<List<BillModel>>((ref) {
  final repo = ref.watch(billRepositoryProvider);
  return repo.watchAll();
});

final billByIdProvider = FutureProvider.family<BillModel?, String>((ref, id) {
  final repo = ref.watch(billRepositoryProvider);
  return repo.getById(id);
});
