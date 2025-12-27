## 0.0.10+2

* Initial release of LPE (Learmond Pay Element).
* Provides a reusable payment sheet for Flutter apps.
* Built on Stripe.
* Supports card, US bank, EU bank, Apple Pay, and Google Pay payments.
* Modal bottom sheet UI and secure WebView-based payment collection.
* Easy API for payment confirmation and result handling.
* Uses Native Apple Pay and Google Pay functions. 
* Add `LearmondPayButtons` - a single-line widget that renders Card/Bank and native pay buttons in a 3+2 layout (3 buttons on the top row (Card, US Bank, EU Bank), 2 centered on the bottom row (Apple Pay, Google Pay)).
* Seperated LearmondPayButtons for single use as needed use. 
* Includes individual button widgets: `LearmondCardButton`, `LearmondUSBankButton`, `LearmondEUBankButton`, `LearmondApplePayButton`, `LearmondGooglePayButton`.
* Added merchant summary support and `SummaryLineItem` to pass merchant name, info and a list of summary lines to the paysheet (`merchantArgs.summaryItems`).
* Call LPE_config.init to set your apple and google merchant IDs.
* Consistent button sizing and layout. 
* Improved README and INSTRUCTIONS with widget usage examples and setup notes for Apple/Google native pay.
