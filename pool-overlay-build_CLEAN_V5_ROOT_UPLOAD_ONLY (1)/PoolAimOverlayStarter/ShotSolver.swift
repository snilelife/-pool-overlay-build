import UIKit

struct Vec2: Equatable {
    var x: CGFloat
    var y: CGFloat

    init(_ x: CGFloat, _ y: CGFloat) {
        self.x = x
        self.y = y
    }

    init(_ p: CGPoint) {
        self.x = p.x
        self.y = p.y
    }

    var point: CGPoint { CGPoint(x: x, y: y) }
    var length: CGFloat { sqrt(x * x + y * y) }
    var lengthSquared: CGFloat { x * x + y * y }

    func normalized() -> Vec2 {
        let l = length
        guard l > 0.0001 else { return Vec2(1, 0) }
        return Vec2(x / l, y / l)
    }

    func dot(_ other: Vec2) -> CGFloat { x * other.x + y * other.y }

    static func + (lhs: Vec2, rhs: Vec2) -> Vec2 { Vec2(lhs.x + rhs.x, lhs.y + rhs.y) }
    static func - (lhs: Vec2, rhs: Vec2) -> Vec2 { Vec2(lhs.x - rhs.x, lhs.y - rhs.y) }
    static func * (lhs: Vec2, rhs: CGFloat) -> Vec2 { Vec2(lhs.x * rhs, lhs.y * rhs) }
    static func / (lhs: Vec2, rhs: CGFloat) -> Vec2 { Vec2(lhs.x / rhs, lhs.y / rhs) }
}

struct PoolBall {
    let position: CGPoint
    let number: Int
}

struct PoolTableSnapshot {
    let tableRect: CGRect
    let pockets: [CGPoint]
    let objectBalls: [PoolBall]
    let cueBall: CGPoint
    let ballRadius: CGFloat
    let pocketRadius: CGFloat
}

struct AimSettings {
    var enableLines = true
    var keepLine = true
    var manualPocket = true
    var showCuePath = true
    var showObjectPath = true
    var showCueAfterHit = true
    var showGhostBall = true
    var showLandingPointers = true
    var showCalibrationBox = false
    var selectedPocketIndex = 5
    var lineLength: CGFloat = 900
    var cueBounces = 2
    var objectBounces = 1
}

struct PredictionSegment {
    let start: CGPoint
    let end: CGPoint
}

struct PredictionResult {
    var cueSegments: [PredictionSegment] = []
    var objectSegments: [PredictionSegment] = []
    var cueAfterHitSegments: [PredictionSegment] = []
    var ghostBall: CGPoint?
    var selectedObjectBall: CGPoint?
    var selectedPocket: CGPoint?
    var landingPointers: [CGPoint] = []
}

final class ShotSolver {
    func solve(snapshot: PoolTableSnapshot, aimDirection: CGPoint, settings: AimSettings) -> PredictionResult {
        guard settings.enableLines else { return PredictionResult() }

        let aim = Vec2(aimDirection).normalized()
        let pocket = snapshot.pockets[safe: settings.selectedPocketIndex] ?? snapshot.pockets.last ?? CGPoint(x: snapshot.tableRect.maxX, y: snapshot.tableRect.maxY)
        let selectedBall = pickBestObjectBall(snapshot: snapshot, aim: aim) ?? snapshot.objectBalls.first
        var result = PredictionResult()
        result.selectedPocket = pocket
        result.selectedObjectBall = selectedBall?.position

        if let objectBall = selectedBall {
            let objectToPocket = (Vec2(pocket) - Vec2(objectBall.position)).normalized()
            let ghost = Vec2(objectBall.position) - objectToPocket * (snapshot.ballRadius * 2.0)
            result.ghostBall = ghost.point

            if settings.showCuePath {
                let target = settings.showGhostBall ? ghost.point : objectBall.position
                result.cueSegments = directOrBouncedPath(from: snapshot.cueBall,
                                                         toward: target,
                                                         rect: snapshot.tableRect.insetBy(dx: snapshot.ballRadius, dy: snapshot.ballRadius),
                                                         maxDistance: settings.lineLength,
                                                         maxBounces: settings.cueBounces)
            }

            if settings.showObjectPath {
                result.objectSegments = directOrBouncedPath(from: objectBall.position,
                                                            toward: pocket,
                                                            rect: snapshot.tableRect.insetBy(dx: snapshot.ballRadius, dy: snapshot.ballRadius),
                                                            maxDistance: settings.lineLength,
                                                            maxBounces: settings.objectBounces)
            }

            if settings.showCueAfterHit {
                let after = approximateCueAfterHitDirection(cueAim: aim, objectDirection: objectToPocket)
                let start = objectBall.position
                result.cueAfterHitSegments = bouncedRay(from: start,
                                                        direction: after,
                                                        rect: snapshot.tableRect.insetBy(dx: snapshot.ballRadius, dy: snapshot.ballRadius),
                                                        maxDistance: settings.lineLength * 0.55,
                                                        maxBounces: max(1, settings.cueBounces))
            }
        } else if settings.showCuePath {
            result.cueSegments = bouncedRay(from: snapshot.cueBall,
                                            direction: aim,
                                            rect: snapshot.tableRect.insetBy(dx: snapshot.ballRadius, dy: snapshot.ballRadius),
                                            maxDistance: settings.lineLength,
                                            maxBounces: settings.cueBounces)
        }

        if settings.showLandingPointers {
            result.landingPointers = (result.cueSegments + result.objectSegments + result.cueAfterHitSegments).map { $0.end }
        }

        return result
    }

    private func pickBestObjectBall(snapshot: PoolTableSnapshot, aim: Vec2) -> PoolBall? {
        let cue = Vec2(snapshot.cueBall)
        let collisionRadius = snapshot.ballRadius * 2.0
        var best: (ball: PoolBall, distance: CGFloat)?

        for ball in snapshot.objectBalls {
            let rel = Vec2(ball.position) - cue
            let projection = rel.dot(aim)
            guard projection > 0 else { continue }
            let closestSquared = max(0, rel.lengthSquared - projection * projection)
            guard closestSquared <= collisionRadius * collisionRadius else { continue }
            let hitDistance = projection - sqrt(max(0, collisionRadius * collisionRadius - closestSquared))
            if hitDistance > 0, best == nil || hitDistance < best!.distance {
                best = (ball, hitDistance)
            }
        }

        return best?.ball ?? snapshot.objectBalls.min { a, b in
            let da = (Vec2(a.position) - cue).lengthSquared
            let db = (Vec2(b.position) - cue).lengthSquared
            return da < db
        }
    }

    private func directOrBouncedPath(from start: CGPoint, toward target: CGPoint, rect: CGRect, maxDistance: CGFloat, maxBounces: Int) -> [PredictionSegment] {
        let direction = (Vec2(target) - Vec2(start)).normalized()
        return bouncedRay(from: start, direction: direction, rect: rect, maxDistance: maxDistance, maxBounces: maxBounces)
    }

    private func bouncedRay(from start: CGPoint, direction: Vec2, rect: CGRect, maxDistance: CGFloat, maxBounces: Int) -> [PredictionSegment] {
        var segments: [PredictionSegment] = []
        var current = Vec2(start)
        var dir = direction.normalized()
        var remaining = maxDistance
        let epsilon: CGFloat = 0.25

        for _ in 0...max(0, maxBounces) {
            guard remaining > 1 else { break }
            let hit = nextWallHit(from: current, direction: dir, rect: rect)
            let distance = min(hit.distance, remaining)
            let end = current + dir * distance
            segments.append(PredictionSegment(start: current.point, end: end.point))
            remaining -= distance

            if distance < hit.distance - 0.5 { break }
            dir = reflect(dir, normal: hit.normal).normalized()
            current = end + dir * epsilon
        }

        return segments
    }

    private func nextWallHit(from start: Vec2, direction: Vec2, rect: CGRect) -> (distance: CGFloat, normal: Vec2) {
        let large: CGFloat = 10_000
        var bestDistance = large
        var bestNormal = Vec2(0, -1)
        let minX = rect.minX, maxX = rect.maxX, minY = rect.minY, maxY = rect.maxY

        if direction.x > 0.0001 {
            let t = (maxX - start.x) / direction.x
            if t > 0, t < bestDistance { bestDistance = t; bestNormal = Vec2(-1, 0) }
        } else if direction.x < -0.0001 {
            let t = (minX - start.x) / direction.x
            if t > 0, t < bestDistance { bestDistance = t; bestNormal = Vec2(1, 0) }
        }

        if direction.y > 0.0001 {
            let t = (maxY - start.y) / direction.y
            if t > 0, t < bestDistance { bestDistance = t; bestNormal = Vec2(0, -1) }
        } else if direction.y < -0.0001 {
            let t = (minY - start.y) / direction.y
            if t > 0, t < bestDistance { bestDistance = t; bestNormal = Vec2(0, 1) }
        }

        return (bestDistance, bestNormal)
    }

    private func reflect(_ direction: Vec2, normal: Vec2) -> Vec2 {
        direction - normal * (2.0 * direction.dot(normal))
    }

    private func approximateCueAfterHitDirection(cueAim: Vec2, objectDirection: Vec2) -> Vec2 {
        let transfer = objectDirection * cueAim.dot(objectDirection)
        let tangent = cueAim - transfer
        if tangent.length > 0.05 { return tangent.normalized() }
        return Vec2(-objectDirection.y, objectDirection.x).normalized()
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
