import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

/// Ticket QR code drawn on the device; no network needed at the meeting point.
public struct QRCodeView: View {
    private let text: String

    public init(text: String) {
        self.text = text
    }

    public var body: some View {
        Group {
            if let image = Self.makeImage(from: text) {
                Image(decorative: image, scale: 1)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(systemName: "qrcode")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(Color.nlDeep)
            }
        }
        .padding(12)
        .background(Color.white, in: RoundedRectangle(cornerRadius: NLMetrics.smallCornerRadius, style: .continuous))
        .accessibilityLabel(text)
    }

    static func makeImage(from text: String) -> CGImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(text.utf8)
        filter.correctionLevel = "M"
        guard let output = filter.outputImage?.transformed(by: CGAffineTransform(scaleX: 10, y: 10)) else {
            return nil
        }
        return CIContext().createCGImage(output, from: output.extent)
    }
}
