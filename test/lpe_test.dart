import 'package:flutter_test/flutter_test.dart';

import 'package:lpe/lpe.dart';

void main() {
  test('PaymentResult constructs', () {
    final result = const PaymentResult(success: true);
    expect(result.success, true);
  });
}
