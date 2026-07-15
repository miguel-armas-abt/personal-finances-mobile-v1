import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/mapper/category_request_mapper.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/repository/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._transport)
    : _api = FinancesApi(dio: _transport.dio).getExpenseCategoryApi();

  final ApiTransport _transport;
  final ExpenseCategoryApi _api;

  @override
  Future<List<ExpenseCategory>> findAll() => _transport.run(() async {
    final response = await _api.findAllCategories(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('findAllCategories'),
    );
    return mapCategories(requireValue(response.data, 'categories'));
  });

  @override
  Future<ExpenseCategory> create(ExpenseCategory category) =>
      _transport.run(() async {
        final response = await _api.createExpenseCategory(
          authorization: await _transport.authorization(),
          callerName: _transport.callerName,
          traceParent: _transport.trace(),
          extra: _transport.operation('createExpenseCategory'),
          expenseCategoryCreate: toCreateCategoryDto(category),
        );
        return mapCategory(requireValue(response.data, 'category'));
      });

  @override
  Future<ExpenseCategory> update(
    String categoryId,
    ExpenseCategory category, {
    required bool updateExistingExpenses,
  }) => _transport.run(() async {
    final response = await _api.updateExpenseCategory(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('updateExpenseCategory'),
      categoryId: categoryId,
      expenseCategoryUpdate: toUpdateCategoryDto(
        category,
        updateExistingExpenses: updateExistingExpenses,
      ),
    );
    final updated = mapCategory(requireValue(response.data, 'category'));
    if (updated.id != categoryId) {
      throw const FormatException('Unexpected category ID in update response');
    }
    return updated;
  });

  @override
  Future<void> delete(String categoryId) => _transport.run(() async {
    await _api.deleteExpenseCategory(
      authorization: await _transport.authorization(),
      callerName: _transport.callerName,
      traceParent: _transport.trace(),
      extra: _transport.operation('deleteExpenseCategory'),
      categoryId: categoryId,
    );
  });

  @override
  Future<int> assignExisting({required bool overwriteExistingCategories}) =>
      _transport.run(() async {
        final response = await _api.assignCategories(
          authorization: await _transport.authorization(),
          callerName: _transport.callerName,
          traceParent: _transport.trace(),
          extra: _transport.operation('assignCategories'),
          expenseCategoryAssignmentRequestDto:
              ExpenseCategoryAssignmentRequestDto(
                overwriteExistingCategories: overwriteExistingCategories,
              ),
        );
        if (response.statusCode == 204) return 0;
        return requireValue(response.data?.ids, 'updated IDs').length;
      });
}
