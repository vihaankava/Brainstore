import Foundation
import CoreImage
import CoreImage.CIFilterBuiltins
import UIKit

class QRService {

    // MARK: - Generate Single QR Code

    func generateQRCode(for productId: String, size: CGSize = CGSize(width: 200, height: 200)) -> UIImage? {
        guard let data = productId.data(using: .utf8) else { return nil }

        let filter = CIFilter.qrCodeGenerator()
        filter.message = data
        filter.correctionLevel = "H"

        guard let outputImage = filter.outputImage else { return nil }

        let scaleX = size.width / outputImage.extent.width
        let scaleY = size.height / outputImage.extent.height
        let scaledImage = outputImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))

        let context = CIContext()
        guard let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) else { return nil }

        return UIImage(cgImage: cgImage)
    }

    // MARK: - Generate QR Sheet (batch print)

    func generateQRSheet(for products: [Product], codesPerRow: Int = 3, codeSize: CGFloat = 150) -> UIImage? {
        guard !products.isEmpty else { return nil }

        let padding: CGFloat = 20
        let labelHeight: CGFloat = 40
        let cellWidth = codeSize + padding
        let cellHeight = codeSize + labelHeight + padding

        let rows = Int(ceil(Double(products.count) / Double(codesPerRow)))
        let sheetWidth = CGFloat(codesPerRow) * cellWidth + padding
        let sheetHeight = CGFloat(rows) * cellHeight + padding

        let renderer = UIGraphicsImageRenderer(size: CGSize(width: sheetWidth, height: sheetHeight))

        return renderer.image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: sheetWidth, height: sheetHeight))

            for (index, product) in products.enumerated() {
                let col = index % codesPerRow
                let row = index / codesPerRow

                let x = CGFloat(col) * cellWidth + padding / 2
                let y = CGFloat(row) * cellHeight + padding / 2

                // Draw QR code
                if let qrImage = generateQRCode(for: product.id ?? product.name, size: CGSize(width: codeSize, height: codeSize)) {
                    qrImage.draw(in: CGRect(x: x, y: y, width: codeSize, height: codeSize))
                }

                // Draw label
                let labelText = "\(product.name)\nAisle \(product.aisle), Bin \(product.bin)"
                let attributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 9),
                    .foregroundColor: UIColor.black
                ]
                let labelRect = CGRect(x: x, y: y + codeSize + 2, width: codeSize, height: labelHeight)
                labelText.draw(in: labelRect, withAttributes: attributes)
            }
        }
    }
}
