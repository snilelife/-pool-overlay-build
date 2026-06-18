import UIKit

private enum CompatColor {
    static let cyan = UIColor(red: 0.00, green: 0.78, blue: 1.00, alpha: 1.00)
}

final class DemoPoolTableView: UIView {
    var prediction: PredictionResult? { didSet { setNeedsDisplay() } }
    var settings = AimSettings() { didSet { setNeedsDisplay() } }
    var aimPoint = CGPoint.zero { didSet { setNeedsDisplay() } }

    private var tableRect: CGRect { bounds.insetBy(dx: 28, dy: 28) }
    private let ballRadius: CGFloat = 10
    private let pocketRadius: CGFloat = 20

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isMultipleTouchEnabled = true
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    func currentSnapshot() -> PoolTableSnapshot {
        let rect = tableRect
        let pockets = [
            CGPoint(x: rect.minX, y: rect.minY),
            CGPoint(x: rect.midX, y: rect.minY),
            CGPoint(x: rect.maxX, y: rect.minY),
            CGPoint(x: rect.minX, y: rect.maxY),
            CGPoint(x: rect.midX, y: rect.maxY),
            CGPoint(x: rect.maxX, y: rect.maxY)
        ]
        let cue = CGPoint(x: rect.minX + rect.width * 0.24, y: rect.midY + rect.height * 0.18)
        let balls = [
            PoolBall(position: CGPoint(x: rect.minX + rect.width * 0.58, y: rect.midY - rect.height * 0.04), number: 3),
            PoolBall(position: CGPoint(x: rect.minX + rect.width * 0.70, y: rect.midY + rect.height * 0.18), number: 8),
            PoolBall(position: CGPoint(x: rect.minX + rect.width * 0.78, y: rect.midY - rect.height * 0.18), number: 12),
            PoolBall(position: CGPoint(x: rect.minX + rect.width * 0.48, y: rect.midY + rect.height * 0.27), number: 10)
        ]
        return PoolTableSnapshot(tableRect: rect, pockets: pockets, objectBalls: balls, cueBall: cue, ballRadius: ballRadius, pocketRadius: pocketRadius)
    }

    override func draw(_ drawRect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        let snapshot = currentSnapshot()
        drawBackground(context, snapshot: snapshot)
        drawBalls(snapshot: snapshot)
        drawPrediction(snapshot: snapshot)
        drawAimHandle(snapshot: snapshot)
    }

    private func drawBackground(_ context: CGContext, snapshot: PoolTableSnapshot) {
        let rail = bounds.insetBy(dx: 4, dy: 4)
        let railPath = UIBezierPath(roundedRect: rail, cornerRadius: 28)
        UIColor(red: 0.23, green: 0.10, blue: 0.06, alpha: 1).setFill()
        railPath.fill()

        let felt = UIBezierPath(roundedRect: snapshot.tableRect, cornerRadius: 18)
        UIColor(red: 0.05, green: 0.32, blue: 0.30, alpha: 1).setFill()
        felt.fill()

        UIColor(white: 1, alpha: 0.09).setStroke()
        felt.lineWidth = 2
        felt.stroke()

        for pocket in snapshot.pockets {
            UIColor.black.setFill()
            UIBezierPath(ovalIn: CGRect(x: pocket.x - pocketRadius, y: pocket.y - pocketRadius, width: pocketRadius * 2, height: pocketRadius * 2)).fill()
        }

        if settings.showCalibrationBox {
            UIColor.systemOrange.setStroke()
            let box = UIBezierPath(rect: snapshot.tableRect.insetBy(dx: ballRadius, dy: ballRadius))
            box.lineWidth = 2
            box.stroke()
        }
    }

    private func drawBalls(snapshot: PoolTableSnapshot) {
        drawBall(center: snapshot.cueBall, color: .white, label: "")
        let colors: [UIColor] = [.systemRed, .black, .systemPurple, .systemOrange]
        for (index, ball) in snapshot.objectBalls.enumerated() {
            drawBall(center: ball.position, color: colors[index % colors.count], label: "\(ball.number)")
        }
    }

    private func drawBall(center: CGPoint, color: UIColor, label: String) {
        let rect = CGRect(x: center.x - ballRadius, y: center.y - ballRadius, width: ballRadius * 2, height: ballRadius * 2)
        color.setFill()
        UIBezierPath(ovalIn: rect).fill()
        UIColor(white: 0, alpha: 0.55).setStroke()
        UIBezierPath(ovalIn: rect).stroke()
        if !label.isEmpty {
            let attrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 8), .foregroundColor: UIColor.white]
            let size = label.size(withAttributes: attrs)
            label.draw(at: CGPoint(x: center.x - size.width / 2, y: center.y - size.height / 2), withAttributes: attrs)
        }
    }

    private func drawPrediction(snapshot: PoolTableSnapshot) {
        guard let prediction = prediction, settings.enableLines else { return }

        if settings.showCuePath { drawSegments(prediction.cueSegments, color: UIColor.white.withAlphaComponent(0.95), width: 2.4) }
        if settings.showObjectPath { drawSegments(prediction.objectSegments, color: UIColor.systemYellow.withAlphaComponent(0.95), width: 2.2) }
        if settings.showCueAfterHit { drawSegments(prediction.cueAfterHitSegments, color: UIColor.systemBlue.withAlphaComponent(0.9), width: 2.0) }

        if let ghost = prediction.ghostBall, settings.showGhostBall {
            drawRing(center: ghost, radius: ballRadius + 3, color: UIColor.systemPink.withAlphaComponent(0.95), width: 2)
        }
        if let pocket = prediction.selectedPocket {
            drawRing(center: pocket, radius: pocketRadius + 5, color: UIColor.systemGreen.withAlphaComponent(0.95), width: 3)
        }
        if settings.showLandingPointers {
            for point in prediction.landingPointers {
                drawRing(center: point, radius: 7, color: UIColor.systemTeal.withAlphaComponent(0.9), width: 2)
            }
        }
    }

    private func drawSegments(_ segments: [PredictionSegment], color: UIColor, width: CGFloat) {
        color.setStroke()
        for segment in segments {
            let path = UIBezierPath()
            path.move(to: segment.start)
            path.addLine(to: segment.end)
            path.lineWidth = width
            path.stroke()
        }
    }

    private func drawRing(center: CGPoint, radius: CGFloat, color: UIColor, width: CGFloat) {
        color.setStroke()
        let path = UIBezierPath(ovalIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
        path.lineWidth = width
        path.stroke()
    }

    private func drawAimHandle(snapshot: PoolTableSnapshot) {
        CompatColor.cyan.withAlphaComponent(0.7).setStroke()
        let path = UIBezierPath()
        path.move(to: snapshot.cueBall)
        path.addLine(to: aimPoint)
        path.lineWidth = 1.2
        path.setLineDash([5, 5], count: 2, phase: 0)
        path.stroke()
        drawRing(center: aimPoint, radius: 8, color: CompatColor.cyan, width: 2)
    }
}
