import SwiftUI
import CoreLocation

struct AreaInfoSheet: View {
    let info: AreaInfo
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    headerSection
                    areasSection
                    dimensionsSection
                    boundariesSection
                    verticesSection
                }
                .padding()
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("تفاصيل المنطقة")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("تم") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - الأقسام

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(info.name)
                .font(.title2.bold())
            Text("\(info.vertexCount) نقطة حدود")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var areasSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("المساحة")
            infoRow(icon: "square.dashed",
                    label: "متر مربع",
                    value: num(info.areaSqMeters) + " م²")
            infoRow(icon: "square.grid.3x3",
                    label: "دونم عراقي",
                    value: num(info.areaDonums) + " دونم",
                    note: "1 دونم = 2500 م²")
            infoRow(icon: "square.grid.4x3.fill",
                    label: "هكتار",
                    value: num(info.areaHectares) + " هكتار",
                    note: "1 هكتار = 10000 م²")
        }
    }

    private var dimensionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("الأبعاد")
            infoRow(icon: "ruler",
                    label: "المحيط",
                    value: Coords.formatDistance(info.perimeter))
            infoRow(icon: "arrow.up.and.down",
                    label: "العمق (شمال-جنوب)",
                    value: Coords.formatDistance(info.heightMeters))
            infoRow(icon: "arrow.left.and.right",
                    label: "العرض (شرق-غرب)",
                    value: Coords.formatDistance(info.widthMeters))
        }
    }

    private var boundariesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("الحدود والأضلاع")
            ForEach(Array(info.sides.enumerated()), id: \.offset) { index, side in
                HStack {
                    Text("الضلع \(index + 1)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(Coords.formatDistance(side))
                            .font(.subheadline.bold())
                        Text("اتجاه: \(String(format: "%.1f", info.bearings[index]))°")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 6)
                .padding(.horizontal, 10)
                .background(Color.white.opacity(0.04),
                            in: RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    private var verticesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("مركز المنطقة (Centroid)")
            VStack(alignment: .leading, spacing: 4) {
                Text("UTM  " + Coords.utmString(info.centroid))
                Text("MGRS " + Coords.mgrsString(info.centroid))
                Text(Coords.ddString(info.centroid))
            }
            .font(.system(size: 12, design: .monospaced))
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.05),
                        in: RoundedRectangle(cornerRadius: 12))

            sectionTitle("رؤوس الحدود")
            ForEach(Array(info.coords.enumerated()), id: \.offset) { index, c in
                HStack {
                    Text("\(index + 1)")
                        .font(.caption.bold())
                        .foregroundColor(.orange)
                        .frame(width: 24, alignment: .leading)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(String(format: "%.6f, %.6f",
                                    c.latitude, c.longitude))
                            .font(.system(size: 12, design: .monospaced))
                        Text("UTM " + Coords.utmString(c))
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding(.vertical, 4)
            }
        }
    }

    // MARK: - مكوّنات مساعدة

    private func sectionTitle(_ t: String) -> some View {
        Text(t)
            .font(.headline)
            .foregroundColor(.orange)
    }

    private func infoRow(icon: String, label: String,
                         value: String, note: String? = nil) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.orange)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.headline)
                if let n = note {
                    Text(n)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            Spacer()
        }
        .padding(12)
        .background(Color.white.opacity(0.05),
                    in: RoundedRectangle(cornerRadius: 12))
    }

    private func num(_ n: Double) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 2
        f.minimumFractionDigits = 0
        f.groupingSeparator = ","
        f.usesGroupingSeparator = true
        f.locale = Locale(identifier: "en_US")
        return f.string(from: NSNumber(value: n)) ?? String(format: "%.2f", n)
    }
}