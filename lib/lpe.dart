/// Main library entry point for Learmond Pay Element (LPE).
///
/// Exports the payment sheet and result classes.
library lpe;

// Re-export the paysheet package so consumers can call `Paysheet.instance`.
// Use the external package's `Paysheet` (includes built-in card entry UI).
export 'package:paysheet/paysheet.dart';

// Export the LpeConfig class explicitly from lpe_config.dart and the
// main public API from paysheet.dart. Using `show` reduces the risk of
// ambiguous exports when multiple files might define symbols with the
// same name (or accidentally re-export them).
export 'src/lpe_config.dart' show LpeConfig;
export 'src/learmondpaybuttons.dart' show LearmondPayButtons, LearmondNativePay;
export 'src/summary_line_item.dart' show SummaryLineItem;
// Utility for building merchantArgs in a structured way
export 'src/merchant_args_controller.dart'
    show MerchantArgsController; // Merchant args helper
export 'src/merchant_arg_builder.dart'
    show
        buildMerchantArgs,
        buildMerchantArgsFromAmount,
        setMerchantArgsBuilder,
        clearMerchantArgsBuilder;
