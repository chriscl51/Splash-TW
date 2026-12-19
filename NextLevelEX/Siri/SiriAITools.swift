import AppIntents

// Siri AI Developer Preview (iOS 27.3 beta): marks the actions Siri AI may call
// as tools. Apple's docs describe this as the `@AppIntent(.tool)` macro adding
// `ToolIntent` conformance.
//
// TEMPORARILY OFF: the plain `extension …: ToolIntent {}` form failed to build
// with Xcode 27.3 beta. Siri still sees FindExperiencesIntent and NextTripIntent
// as regular App Intents. Re-enable once the right form is confirmed from the
// compiler error (change `false` to `compiler(>=6.4)`).

#if false
@available(iOS 27.0, *)
extension FindExperiencesIntent: ToolIntent {}

@available(iOS 27.0, *)
extension NextTripIntent: ToolIntent {}
#endif
