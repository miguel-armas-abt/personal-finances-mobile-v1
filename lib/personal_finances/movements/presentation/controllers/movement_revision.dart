import 'package:flutter_riverpod/flutter_riverpod.dart';

final movementRevisionProvider =
    NotifierProvider<MovementRevisionController, int>(
      MovementRevisionController.new,
    );

class MovementRevisionController extends Notifier<int> {
  @override
  int build() => 0;

  void increment() => state++;
}
