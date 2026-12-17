import '../data/task_models.dart';

const _orderStep = 100;
const _orderMax = 32767;

/// Vazifani ustunning [index] o'rniga qo'yish uchun yangi tartib raqamlari: id -> order.
/// Odatda bitta vazifa o'zgaradi; qo'shnilar orasida joy qolmasa butun ustun qayta raqamlanadi.
Map<int, int> placeTask(List<TaskItem> column, int id, int index) {
  final rest = [
    for (final task in column)
      if (task.id != id) task,
  ];
  final at = index.clamp(0, rest.length);
  final before = at > 0 ? rest[at - 1].order : null;
  final after = at < rest.length ? rest[at].order : null;
  final order = switch ((before, after)) {
    (null, null) => _orderStep,
    (final int b, null) => b + _orderStep,
    (null, final int a) => a > 1 ? a ~/ 2 : null,
    (final int b, final int a) => a - b > 1 ? b + (a - b) ~/ 2 : null,
  };
  if (order != null && order <= _orderMax) return {id: order};
  final step = _orderStep < _orderMax ~/ (rest.length + 1) ? _orderStep : _orderMax ~/ (rest.length + 1);
  final ids = [for (final task in rest) task.id]..insert(at, id);
  final current = {for (final task in column) task.id: task.order};
  return {
    for (var i = 0; i < ids.length; i++)
      if (current[ids[i]] != (i + 1) * step) ids[i]: (i + 1) * step,
  };
}
