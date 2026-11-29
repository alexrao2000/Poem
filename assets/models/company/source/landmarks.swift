import Foundation
import Vision

let dir = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let paths = try FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil).filter{$0.pathExtension == "png"}
var observed: [String: Any] = [:]
for path in paths.sorted(by: {$0.path < $1.path}) {
    let identity = path.deletingPathExtension().lastPathComponent
    let request = VNDetectFaceLandmarksRequest()
    let handler = VNImageRequestHandler(url: path)
    do { try handler.perform([request]) } catch { print(identity, error); continue }
    guard let face = request.results?.max(by: { $0.confidence < $1.confidence }), let points = face.landmarks else { continue }
    func imagePoints(_ region: VNFaceLandmarkRegion2D?) -> [[Double]] {
        guard let region else { return [] }
        return region.normalizedPoints.map { point in
            let bounds = face.boundingBox
            return [Double(bounds.minX + point.x*bounds.width), 1-Double(bounds.minY + point.y*bounds.height)]
        }
    }
    observed[identity] = ["nose": imagePoints(points.nose), "lips": imagePoints(points.outerLips),
                          "leftPupil": imagePoints(points.leftPupil), "rightPupil": imagePoints(points.rightPupil)]
}
let rows = try observed.keys.sorted().map { identity in
    let row = try JSONSerialization.data(withJSONObject: observed[identity]!, options: [.sortedKeys])
    return "  \"\(identity)\": \(String(decoding: row, as: UTF8.self))"
}
let document = "{\n" + rows.joined(separator: ",\n") + "\n}\n"
try document.write(to: URL(fileURLWithPath: CommandLine.arguments[2]), atomically: true, encoding: .utf8)
print("Landmarks for \(observed.count) / \(paths.count) portraits")
