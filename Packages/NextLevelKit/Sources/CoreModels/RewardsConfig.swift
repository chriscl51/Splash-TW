import Foundation

/// Stamp card: one stamp per kind of water visited; enough different kinds earn a
/// discount on the next booking. Stays off until the team turns it on.
public struct RewardsConfig: Hashable, Codable, Sendable {
    public let distinctWaterTypesRequired: Int
    public let percentOff: Int
    public let isEnabled: Bool
    public let isSampleData: Bool

    public init(
        distinctWaterTypesRequired: Int,
        percentOff: Int,
        isEnabled: Bool,
        isSampleData: Bool = true
    ) {
        self.distinctWaterTypesRequired = max(distinctWaterTypesRequired, 1)
        self.percentOff = min(max(percentOff, 0), 100)
        self.isEnabled = isEnabled
        self.isSampleData = isSampleData
    }

    public func isRewardEarned(stampedWaterTypes: Set<WaterType>) -> Bool {
        isEnabled && stampedWaterTypes.count >= distinctWaterTypesRequired
    }
}
