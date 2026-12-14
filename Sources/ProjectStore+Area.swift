import Foundation
import CoreLocation

extension ProjectStore {
    /// إضافة منطقة جديدة (مضلع مغلق)
    func addArea(name: String, coords: [CLLocationCoordinate2D]) {
        let shape = MapShape(id: UUID(),
                             name: name,
                             kind: "area",
                             color: "orange",
                             dashed: false,
                             coords: coords)
        shapes.append(shape)
        changed()
    }
}