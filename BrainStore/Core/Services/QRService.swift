import Foundation
import CoreImage
import CoreImage.CIFilterBuiltins
import UIKit

class QRService {

    // MARK: - Single QR Code

    func generateQRCode(for productId: String, size: CGSize = CGSize(width: 200, height: 200)) -> UIImage? {
        guard let data = productId.data(using: .utf8) else { return nil }
        let filter = CIFilter.qrCodeGenerator()
        filter.message = data
        filter.correctionLevel = "H"
        guard let outputImage = filter.outputImage else { return nil }
        let scaleX = size.width / outputImage.extent.width
        let scaleY = size.height / outputImage.extent.height
        let scaled = outputImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
        let context = CIContext()
        guard let cgImage = context.createCGImage(scaled, from: scaled.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }

    // MARK: - 3×3 inch Label (216×216 pt at 72dpi — fits standard label printer)
    // Designed for a 3×3 inch adhesive label:
    //   - QR code takes ~65% of the label height
    //   - Product name, aisle, bin, price in the remaining space
    //   - Clean white background with a thin border

    func generateLabelQR(for product: Product) -> UIImage? {
        guard let productId = product.id else { return nil }

        // 3 inches × 72 dpi = 216 pt. Use 2× for Retina: 432×432
        let labelPt: CGFloat = 216
        let scale: CGFloat = 2
        let size = CGSize(width: labelPt * scale, height: labelPt * scale)

        let qrSize: CGFloat = size.width * 0.62
        let padding: CGFloat = size.width * 0.05
        let textAreaHeight: CGFloat = size.height - qrSize - padding * 2

        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in
            // White background
            UIColor.white.setFill()
            UIRectFill(CGRect(origin: .zero, size: size))

            // Thin border
            let borderRect = CGRect(x: 2, y: 2, width: size.width - 4, height: size.height - 4)
            UIColor(red: 0.09, green: 0.22, blue: 0.42, alpha: 0.25).setStroke()
            let borderPath = UIBezierPath(roundedRect: borderRect, cornerRadius: 8)
            borderPath.lineWidth = 2
            borderPath.stroke()

            // QR code centered in top portion
            if let qrImage = generateQRCode(for: productId, size: CGSize(width: qrSize, height: qrSize)) {
                let qrX = (size.width - qrSize) / 2
                let qrY = padding
                qrImage.draw(in: CGRect(x: qrX, y: qrY, width: qrSize, height: qrSize))
            }

            // Product name — bold, centered
            let nameStyle = NSMutableParagraphStyle()
            nameStyle.alignment = .center
            nameStyle.lineBreakMode = .byTruncatingTail

            let nameFont = UIFont.boldSystemFont(ofSize: 15 * scale * 0.5)
            let nameAttrs: [NSAttributedString.Key: Any] = [
                .font: nameFont,
                .foregroundColor: UIColor(red: 0.09, green: 0.22, blue: 0.42, alpha: 1),
                .paragraphStyle: nameStyle
            ]
            let nameY = qrSize + padding + 4
            let nameRect = CGRect(x: padding, y: nameY, width: size.width - padding * 2, height: textAreaHeight * 0.42)
            (product.name as NSString).draw(in: nameRect, withAttributes: nameAttrs)

            // Location line
            let locationFont = UIFont.systemFont(ofSize: 12 * scale * 0.5)
            let locationAttrs: [NSAttributedString.Key: Any] = [
                .font: locationFont,
                .foregroundColor: UIColor.darkGray,
                .paragraphStyle: nameStyle
            ]
            let locationText = "Aisle \(product.aisle)  ·  Bin \(product.bin)"
            let locationRect = CGRect(x: padding, y: nameY + textAreaHeight * 0.44, width: size.width - padding * 2, height: textAreaHeight * 0.30)
            (locationText as NSString).draw(in: locationRect, withAttributes: locationAttrs)

            // Price — orange accent
            let priceFont = UIFont.boldSystemFont(ofSize: 13 * scale * 0.5)
            let priceAttrs: [NSAttributedString.Key: Any] = [
                .font: priceFont,
                .foregroundColor: UIColor(red: 0.91, green: 0.44, blue: 0.07, alpha: 1),
                .paragraphStyle: nameStyle
            ]
            let priceRect = CGRect(x: padding, y: nameY + textAreaHeight * 0.70, width: size.width - padding * 2, height: textAreaHeight * 0.28)
            (product.formattedPrice as NSString).draw(in: priceRect, withAttributes: priceAttrs)
        }
    }

    // MARK: - Sheet of Labels (4×4 grid, A4/letter size)

    func generateLabelSheet(for products: [Product], codesPerRow: Int = 4) -> UIImage? {
        guard !products.isEmpty else { return nil }

        // US Letter: 8.5 × 11 inches × 72 dpi = 612 × 792 pt, 2× for retina
        let scale: CGFloat = 2
        let pageWidth:  CGFloat = 612 * scale
        let pageHeight: CGFloat = 792 * scale
        let margin:     CGFloat = 20 * scale

        let cols = codesPerRow
        let usableWidth  = pageWidth  - margin * 2
        let cellSize     = usableWidth / CGFloat(cols)
        let rows         = Int(ceil(Double(products.count) / Double(cols)))
        let neededHeight = CGFloat(rows) * cellSize + margin * 2

        let actualHeight = max(pageHeight, neededHeight)
        let sheetSize    = CGSize(width: pageWidth, height: actualHeight)

        let renderer = UIGraphicsImageRenderer(size: sheetSize)
        return renderer.image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: sheetSize))

            for (index, product) in products.enumerated() {
                let col = index % cols
                let row = index / cols
                let x   = margin + CGFloat(col) * cellSize
                let y   = margin + CGFloat(row) * cellSize

                // Draw 3×3 label inside cell with small gap
                let gap: CGFloat = 6 * scale
                let labelRect = CGRect(x: x + gap, y: y + gap, width: cellSize - gap * 2, height: cellSize - gap * 2)

                if let label = generateLabelQR(for: product) {
                    label.draw(in: labelRect)
                }

                // Light grid line
                UIColor(white: 0.85, alpha: 1).setStroke()
                let cellPath = UIBezierPath(rect: CGRect(x: x, y: y, width: cellSize, height: cellSize))
                cellPath.lineWidth = 0.5
                cellPath.stroke()
            }
        }
    }
}
