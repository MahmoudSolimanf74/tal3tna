import 'package:tal3etna/features/bills/data/models/bill_model.dart';
import 'package:tal3etna/shared/data/local/hive_service.dart';

abstract class BillRepository {
  Future<List<BillModel>> getAll();
  Future<BillModel?> getById(String id);
  Future<void> save(BillModel bill);
  Future<void> delete(String id);
  Stream<List<BillModel>> watchAll();
}

class BillRepositoryImpl implements BillRepository {
  BillRepositoryImpl();

  @override
  Future<List<BillModel>> getAll() async {
    final box = HiveService.billsBox;
    return box.values
        .map((e) => BillModel.fromMap(e))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<BillModel?> getById(String id) async {
    final data = HiveService.billsBox.get(id);
    if (data == null) return null;
    return BillModel.fromMap(data);
  }

  @override
  Future<void> save(BillModel bill) async {
    await HiveService.billsBox.put(bill.id, bill.toMap());
  }

  @override
  Future<void> delete(String id) async {
    await HiveService.billsBox.delete(id);
  }

  @override
  Stream<List<BillModel>> watchAll() async* {
    final box = HiveService.billsBox;
    yield await getAll();
    await for (final _ in box.watch()) {
      yield await getAll();
    }
  }
}
