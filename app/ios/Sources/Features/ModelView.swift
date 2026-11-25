import SwiftUI
import RealityKit
import UIKit

/// Makes the picture of the model for the result card: a fresh, larger render of the same
/// parts, turned the way the user left the live preview, standing on a soft round floor.
@MainActor
final class ModelSnapshotter {
    fileprivate weak var view: ARView?
    fileprivate var parts: [Part] = []
    fileprivate var yaw: Float = 0

    /// Rendered behind the app's own screen for a moment, at 3× so it is sharp at 1080 px wide.
    func image(size: CGSize = CGSize(width: 360, height: 280)) async -> UIImage? {
        guard !parts.isEmpty else { return nil }
        if let window = AdService.keyWindow {
            let (stage, root) = Stage.makeView()
            stage.frame = CGRect(origin: .zero, size: size)
            stage.contentScaleFactor = 3
            window.insertSubview(stage, at: 0)
            Stage.build(parts, yaw: yaw, into: root, aspect: Float(size.width / size.height), floor: true)
            try? await Task.sleep(for: .milliseconds(350))          // a few frames to draw
            let picture: UIImage? = await withCheckedContinuation { done in
                stage.snapshot(saveToHDR: false) { done.resume(returning: $0) }
            }
            stage.removeFromSuperview()
            if let picture { return picture }
        }
        // fall back to the preview exactly as it is on screen
        guard let view, view.bounds.width > 0 else { return nil }
        return await withCheckedContinuation { done in
            view.snapshot(saveToHDR: false) { done.resume(returning: $0) }
        }
    }
}

/// Live 3D preview of what is being measured. Drag sideways to turn it.
struct ModelView: View {
    let parts: [Part]
    var snapshotter: ModelSnapshotter?
    @State private var yaw: Float
    @State private var dragStart: Float?

    /// Theme.slab (tokens.json "slab"): the stage matches the answer panel above it.
    static let backdrop = UIColor(hex: 0x141A22)

    init(parts: [Part], startYaw: Float, snapshotter: ModelSnapshotter? = nil) {
        self.parts = parts
        self.snapshotter = snapshotter
        _yaw = State(initialValue: startYaw)
    }

    var body: some View {
        Stage(parts: parts, yaw: yaw, snapshotter: snapshotter)
            .gesture(DragGesture(minimumDistance: 12)
                .onChanged { g in
                    if dragStart == nil { dragStart = yaw }
                    yaw = (dragStart ?? yaw) + Float(g.translation.width) * 0.012
                }
                .onEnded { _ in dragStart = nil })
            .accessibilityElement()
            .accessibilityLabel("3D preview")
            .accessibilityIdentifier("calc.model")
    }
}

/// The RealityKit view itself: no camera feed, a fixed camera, three lights and the model.
private struct Stage: UIViewRepresentable {
    let parts: [Part]
    let yaw: Float
    let snapshotter: ModelSnapshotter?

    final class Coordinator { var root: Entity? }
    func makeCoordinator() -> Coordinator { Coordinator() }

    /// An ARView with no camera feed: fixed camera, three lights, and an empty root for the model.
    static func makeView() -> (ARView, Entity) {
        let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
        view.environment.background = .color(ModelView.backdrop)
        view.isUserInteractionEnabled = false           // the SwiftUI drag above turns the model

        let anchor = AnchorEntity(world: .zero)
        let root = Entity()
        anchor.addChild(root)

        let camera = PerspectiveCamera()
        // 28° tall field of view from 4.36 away: one unit of height fills half the preview
        camera.camera.fieldOfViewInDegrees = 28
        camera.look(at: .zero, from: [0, 1.70, 4.01], relativeTo: nil)
        anchor.addChild(camera)

        // key light from the upper left, softer fill from the right, so faces read as solid
        for (from, intensity) in [(SIMD3<Float>(-2, 4, 3), Float(2300)), (SIMD3<Float>(3, 2, 1), Float(900)), (SIMD3<Float>(0, 3, -4), Float(500))] {
            let light = DirectionalLight()
            light.light.intensity = intensity
            light.look(at: .zero, from: from, relativeTo: nil)
            anchor.addChild(light)
        }
        view.scene.addAnchor(anchor)
        return (view, root)
    }

    func makeUIView(context: Context) -> ARView {
        let (view, root) = Self.makeView()
        context.coordinator.root = root
        remember(view)
        Self.build(parts, yaw: yaw, into: root, floor: true)
        return view
    }

    private func remember(_ view: ARView) {
        snapshotter?.view = view
        snapshotter?.parts = parts
        snapshotter?.yaw = yaw
    }

    func updateUIView(_ view: ARView, context: Context) {
        remember(view)
        if let root = context.coordinator.root { Self.build(parts, yaw: yaw, into: root, floor: true) }
    }

    static func build(_ parts: [Part], yaw: Float, into root: Entity, aspect: Float = 2.2, floor: Bool = false) {
        root.children.removeAll()
        let (center, radius, footprint, floorY) = Model3D.bounds(parts, aspect: aspect)
        let holder = Entity()
        holder.scale = SIMD3(repeating: 1 / radius)
        holder.position = -center / radius
        if floor {
            // A blueprint grid floor under the model, so it sits on a drawing board and reads
            // to scale: 12 cells across the footprint, faint lines, a slightly brighter border.
            let half = footprint * 1.25
            let step = half * 2 / 12
            let thick = half * 0.006
            let faint = UnlitMaterial(color: UIColor(hex: 0x2C3A4C))
            let edge = UnlitMaterial(color: UIColor(hex: 0x3D5068))
            for i in 0...12 {
                let o = -half + Float(i) * step
                let m = (i == 0 || i == 12) ? edge : faint
                let along = ModelEntity(mesh: .generateBox(size: [half * 2, thick * 0.2, thick]), materials: [m])
                along.position = [center.x, floorY - thick, center.z + o]
                let across = ModelEntity(mesh: .generateBox(size: [thick, thick * 0.2, half * 2]), materials: [m])
                across.position = [center.x + o, floorY - thick, center.z]
                holder.addChild(along); holder.addChild(across)
            }
        }
        for part in parts {
            let mesh: MeshResource = part.cylinder
                ? .generateCylinder(height: part.size.y, radius: part.size.x / 2)
                : .generateBox(size: part.size)
            let entity = ModelEntity(mesh: mesh, materials: [SimpleMaterial(color: color(part.tint), roughness: 0.85, isMetallic: false)])
            entity.position = part.center
            if part.tilt != 0 { entity.orientation = simd_quatf(angle: part.tilt, axis: [0, 0, 1]) }
            holder.addChild(entity)
        }
        root.addChild(holder)
        root.orientation = simd_quatf(angle: yaw, axis: [0, 1, 0])
    }

    static func color(_ tint: Part.Tint) -> UIColor {
        switch tint {
        case .concrete: return UIColor(white: 0.74, alpha: 1)
        case .gravel: return UIColor(red: 0.62, green: 0.60, blue: 0.57, alpha: 1)
        case .sand: return UIColor(red: 0.86, green: 0.76, blue: 0.55, alpha: 1)
        case .soil: return UIColor(red: 0.36, green: 0.25, blue: 0.17, alpha: 1)
        case .mulch: return UIColor(red: 0.45, green: 0.26, blue: 0.14, alpha: 1)
        case .asphalt: return UIColor(white: 0.20, alpha: 1)
        case .steel: return UIColor(red: 0.62, green: 0.32, blue: 0.20, alpha: 1)
        case .wall: return UIColor(red: 0.93, green: 0.91, blue: 0.86, alpha: 1)
        case .roof: return UIColor(red: 0.90, green: 0.40, blue: 0.10, alpha: 1)
        case .tile: return UIColor(red: 0.88, green: 0.86, blue: 0.82, alpha: 1)
        case .grout: return UIColor(white: 0.42, alpha: 1)
        case .wood: return UIColor(red: 0.85, green: 0.66, blue: 0.40, alpha: 1)
        case .landing: return UIColor(white: 0.70, alpha: 1)
        }
    }
}
