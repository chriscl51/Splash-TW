// The app target links only the AppFeature product. Re-exporting these modules
// lets app-target code (Siri / App Intents in NextLevelEX/Siri) use the shared
// models, strings and services with a single `import AppFeature`.
@_exported import CoreModels
@_exported import AppStrings
@_exported import DataServices
@_exported import AppEnvironment
