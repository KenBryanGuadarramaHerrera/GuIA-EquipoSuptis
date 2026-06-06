import SwiftUI

struct BusinessRadarView: View {
    let businessData: ExtractedBusinessData
    let onContinue: () -> Void

    @State private var scoreProgress: CGFloat = 0
    @State private var cardsVisible = false
    @State private var zonesVisible = false
    @State private var insightVisible = false
    @Environment(\.dismiss) var dismiss

    // MARK: - Computed data

    private var viabilityScore: Int {
        var base: Int
        switch businessData.businessType {
        case .food:        base = 92
        case .beverages:   base = 88
        case .crafts:      base = 85
        case .clothing:    base = 75
        case .services:    base = 70
        case .electronics: base = 63
        default:           base = 60
        }
        if businessData.mobility == .mobile { base = min(base + 5, 99) }
        switch businessData.businessSize {
        case .medium: base = min(base + 8, 99)
        case .small:  base = min(base + 4, 99)
        default: break
        }
        return base
    }

    private var scoreColor: Color {
        if viabilityScore >= 80 { return Color(red: 0.18, green: 0.8, blue: 0.44) }
        if viabilityScore >= 65 { return Color.sedecoGold }
        return Color.sedecoRed
    }

    private var scoreLabel: String {
        if viabilityScore >= 80 { return "Excelente" }
        if viabilityScore >= 65 { return "Bueno" }
        return "Moderado"
    }

    private var recommendedZones: [(name: String, alcaldia: String, demand: Double, isFIFAHot: Bool)] {
        switch businessData.businessType {
        case .food, .beverages:
            return [
                ("Centro Histórico", "Cuauhtémoc", 0.95, true),
                ("Roma Norte",       "Cuauhtémoc", 0.88, false),
                ("Tlatelolco",       "Cuauhtémoc", 0.82, true)
            ]
        case .crafts:
            return [
                ("Coyoacán",         "Coyoacán",   0.91, false),
                ("Centro Histórico", "Cuauhtémoc", 0.87, true),
                ("Xochimilco",       "Xochimilco", 0.79, false)
            ]
        case .clothing:
            return [
                ("Centro Histórico", "Cuauhtémoc", 0.89, true),
                ("Tepito",           "Cuauhtémoc", 0.85, false),
                ("Polanco",          "M. Hidalgo", 0.76, false)
            ]
        case .electronics:
            return [
                ("Tepito",           "Cuauhtémoc", 0.84, false),
                ("Centro Histórico", "Cuauhtémoc", 0.78, true),
                ("Peralvillo",       "Cuauhtémoc", 0.70, false)
            ]
        default:
            return [
                ("Reforma",          "Cuauhtémoc", 0.84, true),
                ("Polanco",          "M. Hidalgo", 0.80, false),
                ("Santa Fe",         "Álvaro O.",  0.72, false)
            ]
        }
    }

    private var metrics: [(icon: String, label: String, value: String, color: Color)] {
        let demanda: String
        let competencia: String
        switch businessData.businessType {
        case .food, .beverages: demanda = "Muy alta"; competencia = "Media"
        case .crafts:           demanda = "Alta";     competencia = "Baja"
        case .clothing:         demanda = "Alta";     competencia = "Alta"
        default:                demanda = "Media";    competencia = "Media"
        }
        return [
            ("chart.line.uptrend.xyaxis", "Demanda FIFA 2026", demanda,
             Color(red: 0.18, green: 0.8, blue: 0.44)),
            ("person.3.fill", "Competencia en zona", competencia,
             Color.sedecoGold),
            (businessData.mobility == .mobile ? "figure.walk" : "mappin.circle.fill",
             businessData.mobility == .mobile ? "Movilidad" : "Punto fijo",
             businessData.mobility == .mobile ? "Ambulante" : "Establecido",
             Color(red: 0.44, green: 0.62, blue: 1.0)),
            ("star.fill", "Potencial",
             viabilityScore >= 80 ? "Alto" : viabilityScore >= 65 ? "Medio" : "Moderado",
             scoreColor)
        ]
    }

    private var aiInsight: String {
        switch businessData.businessType {
        case .food:
            return "Comida tendrá la mayor demanda en el Mundial. Rutas cercanas a Zócalo y Estadio Azteca aumentan tráfico hasta 3×."
        case .beverages:
            return "Bebidas: segundo giro más rentable en eventos masivos. Posiciónate en zonas fan zone oficiales."
        case .crafts:
            return "Artesanías y souvenirs tienen baja competencia y alta demanda turística. El mejor margen del Mundial."
        case .clothing:
            return "Ropa mundialista tiene alta rotación. Roma y Centro son los corredores más visitados por turistas."
        default:
            return "Tu negocio tiene potencial sólido. Posiciónate cerca de zonas de alta afluencia turística FIFA 2026."
        }
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            Color.sedecoInk.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    headerSection
                    scoreSection
                    metricsSection
                    zonesSection
                    insightSection
                    ctaSection
                }
                .padding(.bottom, 48)
            }
        }
        .onAppear { startAnimations() }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "antenna.radiowaves.left.and.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.sedecoGold)
                Text("SEDECO · Radar de Viabilidad")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.sedecoGold)
                Spacer()
                HStack(spacing: 4) {
                    Circle().fill(Color.sedecoRed).frame(width: 6, height: 6)
                    Text("FIFA 2026")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.6))
                }
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(Capsule().fill(Color.white.opacity(0.07)))
            }

            Text(businessData.businessName ?? "Tu Negocio")
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text(businessData.businessType?.displayName ?? "Negocio")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.5))
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .padding(.bottom, 24)
    }

    // MARK: - Score Ring

    private var scoreSection: some View {
        HStack(spacing: 28) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.07), lineWidth: 11)
                    .frame(width: 114, height: 114)
                Circle()
                    .trim(from: 0, to: scoreProgress * CGFloat(viabilityScore) / 100)
                    .stroke(
                        AngularGradient(colors: [scoreColor.opacity(0.5), scoreColor], center: .center),
                        style: StrokeStyle(lineWidth: 11, lineCap: .round)
                    )
                    .frame(width: 114, height: 114)
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 1) {
                    Text("\(viabilityScore)")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(scoreLabel)
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(scoreColor)
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Índice de viabilidad")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.5))
                ScoreBar(label: "Demanda",     value: min(Double(viabilityScore) / 100 + 0.04, 1), color: Color(red: 0.18, green: 0.8, blue: 0.44))
                ScoreBar(label: "Ubicación",   value: businessData.mobility == .mobile ? 0.88 : 0.72, color: Color.sedecoGold)
                ScoreBar(label: "Competencia", value: 0.62, color: Color(red: 0.44, green: 0.62, blue: 1.0))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.05))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Color.white.opacity(0.09), lineWidth: 1))
        )
        .padding(.horizontal, 20)
        .padding(.bottom, 14)
    }

    // MARK: - Metric Cards

    private var metricsSection: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            ForEach(Array(metrics.enumerated()), id: \.offset) { i, m in
                RadarMetricCard(icon: m.icon, label: m.label, value: m.value, color: m.color)
                    .opacity(cardsVisible ? 1 : 0)
                    .offset(y: cardsVisible ? 0 : 18)
                    .animation(.spring(response: 0.45, dampingFraction: 0.75).delay(Double(i) * 0.07), value: cardsVisible)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 14)
    }

    // MARK: - Zonas Calientes

    private var zonesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.sedecoRed)
                Text("Zonas Calientes CDMX")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
                Text("DENUE · SEDECO")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.3))
            }

            VStack(spacing: 8) {
                ForEach(Array(recommendedZones.enumerated()), id: \.offset) { i, zone in
                    ZoneRow(
                        rank: i + 1,
                        name: zone.name,
                        alcaldia: zone.alcaldia,
                        demand: zone.demand,
                        isFIFAHot: zone.isFIFAHot
                    )
                    .opacity(zonesVisible ? 1 : 0)
                    .offset(x: zonesVisible ? 0 : -20)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(Double(i) * 0.1), value: zonesVisible)
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.05))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.sedecoRed.opacity(0.18), lineWidth: 1))
        )
        .padding(.horizontal, 20)
        .padding(.bottom, 14)
    }

    // MARK: - AI Insight

    private var insightSection: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [Color.sedecoGold, Color.sedecoRed], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 32, height: 32)
                Text("A")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 5) {
                Text("Análisis ARIA")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.sedecoGold)
                Text(aiInsight)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.82))
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.sedecoGold.opacity(0.07))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.sedecoGold.opacity(0.18), lineWidth: 1))
        )
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
        .opacity(insightVisible ? 1 : 0)
        .offset(y: insightVisible ? 0 : 14)
    }

    // MARK: - CTA

    private var ctaSection: some View {
        Button(action: onContinue) {
            HStack(spacing: 8) {
                Image(systemName: "map.fill")
                    .font(.system(size: 16, weight: .semibold))
                Text("Configurar ubicación")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
            }
            .foregroundStyle(Color.sedecoInk)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(colors: [Color.sedecoGold, Color.sedecoGold.opacity(0.82)],
                               startPoint: .leading, endPoint: .trailing)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Animations

    private func startAnimations() {
        withAnimation(.easeOut(duration: 1.2).delay(0.15)) { scoreProgress = 1 }
        withAnimation(.easeOut(duration: 0.45).delay(0.35)) { cardsVisible = true }
        withAnimation(.easeOut(duration: 0.5).delay(0.55))  { zonesVisible = true }
        withAnimation(.easeOut(duration: 0.45).delay(0.9))  { insightVisible = true }
    }
}

// MARK: - Zone Row

private struct ZoneRow: View {
    let rank: Int
    let name: String
    let alcaldia: String
    let demand: Double
    let isFIFAHot: Bool

    @State private var progress: CGFloat = 0

    var body: some View {
        HStack(spacing: 12) {
            Text("#\(rank)")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(rank == 1 ? Color.sedecoGold : Color.white.opacity(0.3))
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(name)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                    if isFIFAHot {
                        Text("FIFA 🔥")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.sedecoRed)
                            .padding(.horizontal, 5).padding(.vertical, 2)
                            .background(Capsule().fill(Color.sedecoRed.opacity(0.15)))
                    }
                }
                Text(alcaldia)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.35))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("\(Int(demand * 100))%")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(demand >= 0.9 ? Color(red: 0.18, green: 0.8, blue: 0.44) : Color.sedecoGold)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.08)).frame(height: 3)
                        Capsule()
                            .fill(demand >= 0.9 ? Color(red: 0.18, green: 0.8, blue: 0.44) : Color.sedecoGold)
                            .frame(width: geo.size.width * progress, height: 3)
                    }
                }
                .frame(width: 64, height: 3)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white.opacity(rank == 1 ? 0.06 : 0.03))
        )
        .onAppear {
            withAnimation(.easeOut(duration: 0.9).delay(Double(rank) * 0.1)) {
                progress = demand
            }
        }
    }
}

// MARK: - Score Bar

struct ScoreBar: View {
    let label: String
    let value: Double
    let color: Color
    @State private var progress: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.4))
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.09)).frame(height: 4)
                    Capsule().fill(color).frame(width: geo.size.width * progress, height: 4)
                }
            }
            .frame(height: 4)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0).delay(0.3)) { progress = value }
        }
    }
}

// MARK: - Metric Card

struct RadarMetricCard: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 3) {
                Text(label)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.4))
                    .lineLimit(1)
                Text(value)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.white.opacity(0.05))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(color.opacity(0.18), lineWidth: 1))
        )
    }
}
