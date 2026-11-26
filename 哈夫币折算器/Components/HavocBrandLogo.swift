import SwiftUI

struct HavocBrandLogo: View {
    var fixedBrandColor: Bool = false
    @Environment(\.colorScheme) private var colorScheme

    private var fillColor: Color {
        if fixedBrandColor || colorScheme == .light {
            Color(red: 0x1E / 255.0, green: 0x58 / 255.0, blue: 0x99 / 255.0)
        } else {
            Color(red: 0x5F / 255.0, green: 0xA3 / 255.0, blue: 0xF5 / 255.0)
        }
    }

    var body: some View {
        Canvas { context, size in
            let sx = size.width / 243.0
            let sy = size.height / 268.0
            let scale = min(sx, sy)
            let ox = (size.width - 243.0 * scale) / 2.0
            let oy = (size.height - 268.0 * scale) / 2.0

            func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
                CGPoint(x: ox + x * scale, y: oy + y * scale)
            }

            var upperLeft = Path()
            upperLeft.move(to: pt(0, 145))
            upperLeft.addLine(to: pt(76, 69))
            upperLeft.addLine(to: pt(76, 207))
            upperLeft.addLine(to: pt(99, 184))
            upperLeft.addLine(to: pt(99, 0))
            upperLeft.addLine(to: pt(145, 46))
            upperLeft.addLine(to: pt(145, 151))
            upperLeft.addLine(to: pt(76, 220))
            upperLeft.closeSubpath()

            var lowerRight = Path()
            lowerRight.move(to: pt(99, 214))
            lowerRight.addLine(to: pt(167.5, 145.5))
            lowerRight.addLine(to: pt(167.5, 69.5))
            lowerRight.addLine(to: pt(243, 145))
            lowerRight.addLine(to: pt(167.5, 220.5))
            lowerRight.addLine(to: pt(167.5, 159))
            lowerRight.addLine(to: pt(145, 181.5))
            lowerRight.addLine(to: pt(145, 244))
            lowerRight.addLine(to: pt(121.5, 267.5))
            lowerRight.addLine(to: pt(99, 245))
            lowerRight.closeSubpath()

            let shading = GraphicsContext.Shading.color(fillColor)
            context.fill(upperLeft, with: shading)
            context.fill(lowerRight, with: shading)
        }
        .accessibilityHidden(true)
    }
}
