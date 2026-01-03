## 0.0.11

* Stable release of LPE (Learmond Pay Element).
* Provides a reusable payment sheet for Flutter apps.
* No longer supports Stripe. Compatibility with any payment service provider. 
* Supports card, US bank, EU bank, Apple Pay, and Google Pay payments.
* Modal bottom sheet UI and secure payment collection.
* Easy API for payment confirmation and result handling.
* Add `LearmondPayButtons` - a single-line widget that renders Card/Bank and native pay buttons in a 3+2 layout (3 buttons on the top row (Card, US Bank, EU Bank), 2 centered on the bottom row (Apple Pay, Google Pay)).
* Uses Native Apple Pay and Google Pay functions. 
* Seperated LearmondPayButtons for single use as needed use. 
* Added merchant summary support and `SummaryLineItem` to pass merchant name, info and a list of summary lines to the paysheet (`merchantArgs.summaryItems`).
* Call LPE_config.init to set your apple and google merchant IDs.
* Consistent button sizing and layout. 
* Improved README and INSTRUCTIONS with widget usage examples and setup notes for Apple/Google native pay.
