import 'package:flutter_test/flutter_test.dart';
import 'package:portfly_app/features/tasks/application/task_order.dart';
import 'package:portfly_app/features/tasks/data/task_models.dart';

TaskItem _task(int id, int order) => TaskItem.fromJson({
  'id': id,
  'port': 1,
  'port_uid': 'abcdefghijk',
  'key': 'K$id',
  'title': 'Task $id',
  'desc': '',
  'type': 'task',
  'group': 'todo',
  'priority': 'medium',
  'status': 'task',
  'level': 'normal',
  'order': order,
  'assignees': <Object?>[],
  'time_spent': 0,
  'timer_started_at': null,
});

void main() {
  test('takes the midpoint when there is room', () {
    expect(placeTask([_task(1, 100), _task(2, 200), _task(3, 300)], 3, 1), {3: 150});
  });

  test('goes after the last task', () {
    expect(placeTask([_task(1, 100), _task(2, 200), _task(3, 50)], 3, 2), {3: 300});
  });

  test('renumbers the column when orders are all zero', () {
    expect(placeTask([_task(1, 0), _task(2, 0), _task(3, 0)], 3, 0), {3: 100, 1: 200, 2: 300});
  });

  test('skips tasks whose order already matches', () {
    expect(placeTask([_task(1, 100), _task(2, 101), _task(3, 500)], 3, 1), {2: 300, 3: 200});
  });

  test('stays inside the small integer range', () {
    final orders = placeTask([_task(1, 32767), _task(2, 5)], 2, 1);
    expect(orders.values.every((o) => o > 0 && o <= 32767), isTrue);
  });
}
