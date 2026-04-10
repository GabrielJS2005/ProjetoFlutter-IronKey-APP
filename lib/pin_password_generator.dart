import 'dart:math';

import 'package:ironkey/password_generator.dart';

class pinPasswordGenerator implements PasswordGenerator {
  @override
  String genarate(int length) {
    const numbers = "012345678";
    final random = Random();

    return List.generate(
      length,
      (_) => numbers[random.nextInt(numbers.length)],
    ).join();
  }
}
