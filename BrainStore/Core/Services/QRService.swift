import Foundation
import CoreImage
import CoreImage.CIFilterBuiltins
import UIKit

class QRService {

    /// Label side in PDF points. 2 inches x 72 points per inch = 144.
    static let labelSide: CGFloat = 144

    // MARK: - Plain QR code

    func generateQRCode(for text: String, size: CGSize = CGSize(width: 200, height: 200)) -> UIImage? {
        guard let data = text.data(using: .utf8) else { return nil }
        let filter = CIFilter.qrCodeGenerator()
        filter.message = data
        filter.correctionLevel = "H"
        guard let outputImage = filter.outputImage else { return nil }

        // Scale with nearest-neighbour sampling so module edges stay sharp.
        let scaleX = size.width / outputImage.extent.width
        let scaleY = size.height / outputImage.extent.height
        let scaled = outputImage
            .samplingNearest()
            .transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))

        let context = CIContext()
        guard let cgImage = context.createCGImage(scaled, from: scaled.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }

    // MARK: - 2x2 inch label drawing

    /// Draws one label into `rect`. Layout is designed on a 144 x 144 pt canvas and scaled.
    private func drawLabel(_ product: Product, in rect: CGRect) {
        guard let productId = product.id else { return }
        let s = rect.width / Self.labelSide

        UIColor.white.setFill()
        UIRectFill(rect)

        // Thin navy border
        let navy = UIColor(red: 0.09, green: 0.22, blue: 0.42, alpha: 1)
        navy.withAlphaComponent(0.35).setStroke()
        let border = UIBezierPath(roundedRect: rect.insetBy(dx: 1.5 * s, dy: 1.5 * s), cornerRadius: 6 * s)
        border.lineWidth = 1 * s
        border.stroke()

        // QR code, centred near the top
        let qrSide = 82 * s
        if let qr = generateQRCode(for: productId, size: CGSize(width: 600, height: 600)) {
            UIGraphicsGetCurrentContext()?.interpolationQuality = .none
            qr.draw(in: CGRect(
                x: rect.minX + (rect.width - qrSide) / 2,
                y: rect.minY + 6 * s,
                width: qrSide,
                height: qrSide
            ))
        }

        let centered = NSMutableParagraphStyle()
        centered.alignment = .center
        centered.lineBreakMode = .byTruncatingTail

        // Product name: up to two lines
        let nameAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 8.5 * s),
            .foregroundColor: navy,
            .paragraphStyle: centered
        ]
        (product.name as NSString).draw(
            in: CGRect(x: rect.minX + 8 * s, y: rect.minY + 91 * s, width: rect.width - 16 * s, height: 22 * s),
            withAttributes: nameAttrs
        )

        // Location
        let locationAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 7 * s, weight: .medium),
            .foregroundColor: UIColor.darkGray,
            .paragraphStyle: centered
        ]
        ("Aisle \(product.aisle)  ·  Bin \(product.bin)" as NSString).draw(
            in: CGRect(x: rect.minX + 8 * s, y: rect.minY + 114 * s, width: rect.width - 16 * s, height: 11 * s),
            withAttributes: locationAttrs
        )

        // Price in safety orange
        let priceAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 8 * s),
            .foregroundColor: UIColor(red: 0.74, green: 0.33, blue: 0, alpha: 1),
            .paragraphStyle: centered
        ]
        (product.formattedPrice as NSString).draw(
            in: CGRect(x: rect.minX + 8 * s, y: rect.minY + 126 * s, width: rect.width - 16 * s, height: 12 * s),
            withAttributes: priceAttrs
        )
    }

    // MARK: - Label preview image

    func generateLabelQR(for product: Product) -> UIImage? {
        guard product.id != nil else { return nil }
        let size = CGSize(width: Self.labelSide, height: Self.labelSide)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 4
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            drawLabel(product, in: CGRect(origin: .zero, size: size))
        }
    }

    // MARK: - Single label PDF (page is exactly 2 x 2 inches)

    func generateLabelPDF(for product: Product) -> URL? {
        guard product.id != nil else { return nil }
        let rect = CGRect(x: 0, y: 0, width: Self.labelSide, height: Self.labelSide)
        let data = UIGraphicsPDFRenderer(bounds: rect).pdfData { ctx in
            ctx.beginPage()
            drawLabel(product, in: rect)
        }
        return writeTemporary(data, name: "label-\(safeFileName(product.name)).pdf")
    }

    // MARK: - Sheet PDF: 20 labels per US Letter page (4 across x 5 down)

    func generateLabelSheetPDF(for products: [Product]) -> URL? {
        let printable = products.filter { $0.id != nil }
        guard !printable.isEmpty else { return nil }

        let page = CGRect(x: 0, y: 0, width: 612, height: 792)
        let columns = 4
        let rows = 5
        let perPage = columns * rows
        let side = Self.labelSide
        let marginX = (page.width - CGFloat(columns) * side) / 2
        let marginY = (page.height - CGFloat(rows) * side) / 2

        let data = UIGraphicsPDFRenderer(bounds: page).pdfData { ctx in
            for (index, product) in printable.enumerated() {
                if index % perPage == 0 { ctx.beginPage() }
                let slot = index % perPage
                let rect = CGRect(
                    x: marginX + CGFloat(slot % columns) * side,
                    y: marginY + CGFloat(slot / columns) * side,
                    width: side,
                    height: side
                )
                drawLabel(product, in: rect)
            }
        }
        return writeTemporary(data, name: "brainstore-labels.pdf")
    }

    // MARK: - Helpers

    private func safeFileName(_ name: String) -> String {
        let allowed = CharacterSet.alphanumerics
        return name.unicodeScalars
            .map { allowed.contains($0) ? Character($0) : "-" }
            .map(String.init)
            .joined()
    }

    private func writeTemporary(_ data: Data, name: String) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            print("QRService: could not write \(name): \(error)")
            return nil
        }
    }
}
