import Foundation
import CoreLocation
import MapKit

// MARK: - النموذج

struct AreaInfo: Identifiable {
    let id = UUID()
    let name: String
    let vertexCount: Int
    let areaSqMeters: Double
    let areaDonums: Double        // دونم عراقي = 2500 م²
    let areaHectares: Double      // هكتار = 10000 م²
    let perimeter: Double
    let sides: [Double]           // أطوال الأضلاع
    let bearings: [Double]        // اتجاه كل ضلع
    let coords: [CLLocationCoordinate2D]
    let centroid: CLLocationCoordinate2D
    let minLat: Double
    let maxLat: Double
    let minLon: Double
    let maxLon: Double
    let widthMeters: Double       // عرض الصندوق المحيط
    let heightMeters: Double      // عمق الصندوق المحيط
}

// MARK: - الحسابات

enum AreaCalc {

    /// المساحة بالمتر المربع (إسقاط محلي + صيغة Shoelace)
    static func area(_ coords: [CLLocationCoordinate2D]) -> Double {
        guard coords.count >= 3 else { return 0 }
        let centerLat = coords.map { $0.latitude }.reduce(0, +) / Double(coords.count)
        let mPerLat = 111_320.0
        let mPerLon = 111_320.0 * cos(centerLat * .pi / 180.0)

        var sum = 0.0
        for i in 0..<coords.count {
            let j = (i + 1) % coords.count
            let x1 = coords[i].longitude * mPerLon
            let y1 = coords[i].latitude * mPerLat
            let x2 = coords[j].longitude * mPerLon
            let y2 = coords[j].latitude * mPerLat
            sum += (x1 * y2 - x2 * y1)
        }
        return abs(sum) / 2.0
    }

    /// المحيط بالمتر (إغلاق تلقائي)
    static func perimeter(_ coords: [CLLocationCoordinate2D]) -> Double {
        guard coords.count >= 2 else { return 0 }
        var total = 0.0
        for i in 0..<coords.count {
            let j = (i + 1) % coords.count
            total += Coords.distance(coords[i], coords[j])
        }
        return total
    }

    /// مركز الثقل (متوسط الرؤوس)
    static func centroid(_ coords: [CLLocationCoordinate2D]) -> CLLocationCoordinate2D {
        guard !coords.isEmpty else { return CLLocationCoordinate2D(latitude: 0, longitude: 0) }
        let lat = coords.map { $0.latitude }.reduce(0, +) / Double(coords.count)
        let lon = coords.map { $0.longitude }.reduce(0, +) / Double(coords.count)
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }

    /// التفاصيل الكاملة
    static func info(name: String, coords: [CLLocationCoordinate2D]) -> AreaInfo {
        let a = area(coords)
        let p = perimeter(coords)
        let c = centroid(coords)

        var sides: [Double] = []
        var bearings: [Double] = []
        for i in 0..<coords.count {
            let j = (i + 1) % coords.count
            sides.append(Coords.distance(coords[i], coords[j]))
            bearings.append(Coords.bearing(from: coords[i], to: coords[j]))
        }

        let lats = coords.map { $0.latitude }
        let lons = coords.map { $0.longitude }
        let minLat = lats.min() ?? 0
        let maxLat = lats.max() ?? 0
        let minLon = lons.min() ?? 0
        let maxLon = lons.max() ?? 0

        let mPerLat = 111_320.0
        let mPerLon = 111_320.0 * cos(c.latitude * .pi / 180.0)
        let heightM = (maxLat - minLat) * mPerLat
        let widthM  = (maxLon - minLon) * mPerLon

        return AreaInfo(
            name: name,
            vertexCount: coords.count,
            areaSqMeters: a,
            areaDonums: a / 2500.0,
            areaHectares: a / 10_000.0,
            perimeter: p,
            sides: sides,
            bearings: bearings,
            coords: coords,
            centroid: c,
            minLat: minLat, maxLat: maxLat,
            minLon: minLon, maxLon: maxLon,
            widthMeters: widthM,
            heightMeters: heightM
        )
    }
}