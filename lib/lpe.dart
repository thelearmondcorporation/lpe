/// Main library entry point for Learmond Pay Element (LPE).
///
/// Exports the payment sheet and result classes.
library lpe;

// Export the LpeConfig class explicitly from lpe_config.dart and the
// main public API from paysheet.dart. Using `show` reduces the risk of
// ambiguous exports when multiple files might define symbols with the
// same name (or accidentally re-export them).
export 'lpe_config.dart' show LpeConfig;
export 'paysheet.dart'
    show
        LearmondPaySheet,
        LearmondNativePay,
        LearmondPayButtons,
        LearmondIndividualButtons,
        LearmondCardButton,
        LearmondUSBankButton,
        LearmondEUBankButton,
        LearmondApplePayButton,
        LearmondGooglePayButton,
        StripePaymentResult;
export 'summary_line_item.dart' show SummaryLineItem;
// Utility for building merchantArgs in a structured way
export 'merchant_args_controller.dart'
    show MerchantArgsController; // Merchant args helper
export 'merchant_arg_builder.dart'
    show
        buildMerchantArgs,
        buildMerchantArgsFromAmount,
        setMerchantArgsBuilder,
        clearMerchantArgsBuilder;
