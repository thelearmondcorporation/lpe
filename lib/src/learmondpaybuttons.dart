// Public wrapper for the Learmond Pay buttons widget.
// This file contains `LearmondPayButtons` and the full paysheet/native-pay
// helpers so the widget is self-contained (no export/import of paysheet_backup).
// removed unused imports
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// removed unused imports: webview, lpe_config, merchant_args_controller
import 'summary_line_item.dart';
import 'merchant_arg_builder.dart';
import 'package:paysheet/paysheet.dart';

Map<String, dynamic>? _computeEffectiveMerchantArgs({
  Map<String, dynamic>? merchantArgs,
  required String amount,
  String? merchantId,
  String? merchantName,
  String? merchantInfo,
  List<SummaryLineItem>? summaryItems,
}) {
  return merchantArgs ??
      buildMerchantArgsFromAmount(
        amount: amount,
        merchantId: merchantId,
        merchantName: merchantName,
        merchantInfo: merchantInfo,
        extraSummaryItems: summaryItems,
      );
}

// Local inline card/native-pay helpers use the `PaymentResult` type from the
// external `paysheet` package. We no longer define a local result type.

// Note: `StripePaymentResult` is provided by the external `paysheet` package
// (re-exported from `lib/lpe.dart`) so we avoid duplicating that type here.

/// Native-pay helper that delegates Apple/Google Pay to platform code.
class LearmondNativePay {
  static const MethodChannel _channel = MethodChannel('lpe/native_pay');

  static Future<PaymentResult> showNativePay(Map<String, dynamic> args) async {
    try {
      final Map<dynamic, dynamic>? res =
          await _channel.invokeMethod('presentNativePay', args);
      debugPrint('LPE LearmondNativePay.showNativePay res: $res');
      if (res == null)
        return const PaymentResult(success: false, error: 'no_response');
      final bool success = res['success'] == true;
      final String? error = res['error']?.toString();
      return PaymentResult(success: success, error: error);
    } on PlatformException catch (e) {
      return PaymentResult(success: false, error: e.message ?? e.toString());
    } catch (e) {
      return PaymentResult(success: false, error: e.toString());
    }
  }
}

/// Widget that displays Learmond Pay buttons for Card, US Bank, EU Bank, Apple Pay, and Google Pay.
class LearmondPayButtons extends StatefulWidget {
  final String? apiKey;
  final String? appleMerchantId; // for Apple Pay
  final String? googleMerchantId;
  final String? merchantName;
  final String? merchantInfo;
  final Map<String, dynamic>? merchantArgs;
  final List<SummaryLineItem>? summaryItems;
  final String amount;
  final String currency;
  final void Function(dynamic result)? onResult;
  final Future<void> Function()? onPay;
  final bool showNativePay;
  final ButtonStyle? buttonStyle;

  const LearmondPayButtons({
    super.key,
    this.apiKey,
    this.appleMerchantId,
    this.merchantArgs,
    this.merchantName,
    this.merchantInfo,
    this.summaryItems,
    this.googleMerchantId,
    this.amount = '0.00',
    this.currency = 'USD',
    this.onResult,
    this.onPay,
    this.showNativePay = true,
    this.buttonStyle,
  });

  @override
  State<LearmondPayButtons> createState() => _LearmondPayButtonsState();
}

class _LearmondPayButtonsState extends State<LearmondPayButtons> {
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final apiKey = widget.apiKey;
    final appleMerchantId = widget.appleMerchantId;
    final googleMerchantId = widget.googleMerchantId;
    final merchantName = widget.merchantName;
    final merchantInfo = widget.merchantInfo;
    final merchantArgs = widget.merchantArgs;
    final summaryItems = widget.summaryItems;
    final amount = widget.amount;
    final currency = widget.currency;
    final onResult = widget.onResult;
    final paysheetOnPay = widget.onPay;
    final showNativePay = widget.showNativePay;
    final buttonStyle = widget.buttonStyle;

    final effectiveMerchantArgs = _computeEffectiveMerchantArgs(
      merchantArgs: merchantArgs,
      amount: amount,
      merchantId: appleMerchantId,
      merchantName: merchantName,
      merchantInfo: merchantInfo,
      summaryItems: summaryItems,
    );

    final style = buttonStyle ??
        ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 14.0),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 3,
          shadowColor: Colors.black12,
          minimumSize: const Size(56, 40),
        );

    final screenWidth = MediaQuery.of(context).size.width;
    const horizontalPadding = 16.0 * 2;
    const spacing = 8.0;
    final availableWidthForThree =
        screenWidth - horizontalPadding - (spacing * 2);
    var buttonWidthThree = availableWidthForThree / 3.0;
    final availableWidthForTwo = screenWidth - horizontalPadding - spacing;
    var buttonWidthTwo = availableWidthForTwo / 2.0;

    if (buttonWidthThree < 88.0) buttonWidthThree = 88.0;
    if (buttonWidthTwo < 76.0) buttonWidthTwo = 76.0;
    if (buttonWidthThree > 360.0) buttonWidthThree = 360.0;
    if (buttonWidthTwo > 220.0) buttonWidthTwo = 220.0;

    final nativeMinWidth = buttonWidthTwo < 100.0 ? 100.0 : buttonWidthTwo;

    Future<void> handlePaysheet(String method) async {
      try {
        // Merge in card-entry configuration when presenting the card paysheet.
        final mergedMerchantArgs = <String, dynamic>{};
        if (effectiveMerchantArgs != null) {
          mergedMerchantArgs.addAll(effectiveMerchantArgs);
        }
        if (method == 'card') {
          // Request the external paysheet render card entry fields
          // below the summary items and above the Pay button.
          mergedMerchantArgs['cardEntry'] = {
            'enabled': true,
            'position': 'below_summary_above_pay',
            // Request raw card fields so the paysheet shows number/expiry/CVC
            'showRawCardFields': true,
          };
        }

        // Prepare optional UI injection for the paysheet when showing
        // the card method. Use the new `UIAdjust.u` injection list so
        // the paysheet will render these widgets below the summary
        // and above the Pay button.
        UIAdjust? uiAdjust;
        Future<void> Function()? onPayWrapper = paysheetOnPay;
        if (method == 'card') {
          final numberCtrl = TextEditingController();
          final expiryCtrl = TextEditingController();
          final cvcCtrl = TextEditingController();

          uiAdjust = UIAdjust(u: [
            const SizedBox(height: 8),
            const Text('Card Details',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: numberCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Card number',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 90,
                  child: TextField(
                    controller: expiryCtrl,
                    decoration: const InputDecoration(
                      labelText: 'MM/YY',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: cvcCtrl,
                    decoration: const InputDecoration(
                      labelText: 'CVC',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ]);

          // Wrap the provided onPay so callers still run their logic.
          onPayWrapper = () async {
            try {
              // On pay you may capture the controllers' values and
              // forward them to your server or to `onResult`.
              if (paysheetOnPay != null) await paysheetOnPay();
            } catch (_) {}
          };
        } else if (method == 'us_bank') {
          final routingCtrl = TextEditingController();
          final accountCtrl = TextEditingController();

          uiAdjust = UIAdjust(u: [
            const SizedBox(height: 8),
            const Text('Bank Account',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: routingCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Routing Number',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: accountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Account Number',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
            const SizedBox(height: 12),
          ]);

          onPayWrapper = () async {
            try {
              // Collect routing/account values here if needed before calling onPay
              if (paysheetOnPay != null) await paysheetOnPay();
            } catch (_) {}
          };
        } else if (method == 'eu_bank') {
          final ibanCtrl = TextEditingController();

          uiAdjust = UIAdjust(u: [
            const SizedBox(height: 8),
            const Text('SEPA', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: ibanCtrl,
              keyboardType: TextInputType.text,
              decoration: const InputDecoration(
                hintText: 'DE89 3704 0044 0532 0130 00',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
            const SizedBox(height: 12),
          ]);

          onPayWrapper = () async {
            try {
              // Capture IBAN if needed before calling paysheet onPay
              if (paysheetOnPay != null) await paysheetOnPay();
            } catch (_) {}
          };
        }

        final sp = await Paysheet.instance.present(
          context,
          method: method,
          amount: amount,
          merchantArgs: mergedMerchantArgs.isEmpty ? null : mergedMerchantArgs,
          uiAdjust: uiAdjust,
          mountOnShow: true,
          onPay: onPayWrapper,
        );
        final result = (sp == null)
            ? const PaymentResult(success: false, error: 'dismissed')
            : PaymentResult(
                success: (sp.success == true),
                error: sp.errorMessage ?? sp.error,
                // raw result not supported on external PaymentResult
              );
        onResult?.call(result);
      } catch (e) {
        onResult?.call(PaymentResult(success: false, error: e.toString()));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              flex: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                    minWidth: buttonWidthThree,
                    maxWidth: buttonWidthThree * 1.2),
                child: ElevatedButton(
                  onPressed: () => handlePaysheet('card'),
                  style: style,
                  child: const Text('Card'),
                ),
              ),
            ),
            const SizedBox(width: 8.0),
            Expanded(
              flex: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                    minWidth: buttonWidthThree,
                    maxWidth: buttonWidthThree * 1.2),
                child: ElevatedButton(
                  onPressed: () => handlePaysheet('us_bank'),
                  style: style,
                  child: const Text('US Bank'),
                ),
              ),
            ),
            const SizedBox(width: 8.0),
            Expanded(
              flex: 2,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: buttonWidthThree * 1.2),
                child: ElevatedButton(
                  onPressed: () => handlePaysheet('eu_bank'),
                  style: style,
                  child: const Text('EU Bank (IBAN)'),
                ),
              ),
            ),
          ],
        ),

        // Summary items (if provided)
        if (summaryItems != null && summaryItems.isNotEmpty) ...[
          const SizedBox(height: 8.0),
          ...summaryItems.map((s) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(s.label),
                    Text('\$${(s.amountCents / 100).toStringAsFixed(2)}')
                  ],
                ),
              )),
        ],

        // Inline card entry form (shows when Card button toggled)
        // Card entry moved into the Paysheet UI; inline card form removed.

        if (showNativePay) ...[
          const SizedBox(height: 8.0),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8.0,
            runSpacing: 8.0,
            children: [
              SizedBox(
                width: nativeMinWidth,
                child: ElevatedButton(
                  onPressed: () async {
                    final args = <String, dynamic>{
                      'method': 'apple_pay',
                      'apiKey': apiKey,
                      'merchantId': appleMerchantId,
                      'merchantName': merchantName,
                      'merchantInfo': merchantInfo,
                      'merchantArgs': effectiveMerchantArgs,
                      'amount': amount,
                      'currency': currency,
                    };
                    final res = await LearmondNativePay.showNativePay(args);
                    onResult?.call(res);
                  },
                  style: style.copyWith(
                    padding: const ButtonStyle().padding,
                    minimumSize: const ButtonStyle().minimumSize,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Transform.translate(
                          offset: const Offset(0, -2),
                          child: const Icon(Icons.apple, size: 20)),
                      Transform.translate(
                          offset: const Offset(-1, 0),
                          child: const Text('Pay')),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: nativeMinWidth,
                child: ElevatedButton(
                  onPressed: () async {
                    final args = <String, dynamic>{
                      'method': 'google_pay',
                      'apiKey': apiKey,
                      'googleGatewayMerchantId': googleMerchantId,
                      'merchantName': merchantName,
                      'merchantInfo': merchantInfo,
                      'merchantArgs': effectiveMerchantArgs,
                      'amount': amount,
                      'currency': currency,
                    };
                    final res = await LearmondNativePay.showNativePay(args);
                    onResult?.call(res);
                  },
                  style: style.copyWith(
                    padding: const ButtonStyle().padding,
                    minimumSize: const ButtonStyle().minimumSize,
                  ),
                  child: const Center(
                    child: Image(
                      image: AssetImage(
                          'static/assets/GPay_Acceptance_Mark_800.png',
                          package: 'lpe'),
                      height: 20,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
