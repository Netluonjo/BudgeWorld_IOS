import SwiftUI

enum ColoringTemplate: String, CaseIterable, Identifiable {
    case teddy = "Gấu Teddy Đáng Yêu"
    case castle = "Lâu Đài Cổ Tích"
    case dolphin = "Cá Heo Nhảy Múa"
    case unicorn = "Kỳ Lân Phép Thuật"

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .teddy: return "🧸"
        case .castle: return "🏰"
        case .dolphin: return "🐬"
        case .unicorn: return "🦄"
        }
    }
}

struct ColoringStroke {
    var points: [CGPoint]
    var color: Color
    var width: CGFloat
}

struct ColoringView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var currentTemplate: ColoringTemplate = .teddy
    @State private var strokes: [ColoringStroke] = []
    @State private var currentStroke: ColoringStroke? = nil
    @State private var selectedColor = AppColors.primaryPink
    @State private var brushWidth: CGFloat = 16
    @State private var showCelebration = false

    let palette: [Color] = [
        Color(hex: "#FF4081"), Color(hex: "#FF5252"), Color(hex: "#FF9100"),
        Color(hex: "#FFD54F"), Color(hex: "#00E676"), Color(hex: "#00B0FF"),
        Color(hex: "#7C4DFF"), Color(hex: "#8D6E63"), Color(hex: "#F8BBD0"),
        Color(hex: "#B2EBF2"), Color(hex: "#1E293B"), Color(hex: "#FFFFFF")
    ]

    var body: some View {
        ZStack {
            AppColors.bgMain.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Bar
                topBar

                // Template Tabs Selector
                templateTabs

                // Canvas with Outline Artwork & Strokes
                canvasCard

                // Color Palette & Brush Slider
                bottomToolbox
            }

            if showCelebration {
                CelebrationOverlay(starsReward: 15) {
                    showCelebration = false
                }
            }
        }
    }

    private var topBar: some View {
        HStack {
            Button {
                SoundManager.playClick()
                presentationMode.wrappedValue.dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.white).shadow(color: Color.black.opacity(0.1), radius: 6))
            }

            Spacer()

            VStack(spacing: 2) {
                Text("🎨 VỞ TÔ MÀU THẦN KỲ")
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundColor(AppColors.primaryPinkDark)

                Text("Thỏa sức sáng tạo tranh tô màu vector")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(AppColors.textSecondary)
            }

            Spacer()

            StarBadgeView()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white.shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4))
    }

    private var templateTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(ColoringTemplate.allCases) { template in
                    Button {
                        SoundManager.playClick()
                        currentTemplate = template
                        strokes.removeAll()
                    } label: {
                        HStack(spacing: 6) {
                            Text(template.emoji)
                            Text(template.rawValue)
                                .font(.system(size: 14, weight: currentTemplate == template ? .bold : .medium, design: .rounded))
                        }
                        .foregroundColor(currentTemplate == template ? AppColors.primaryPinkDark : AppColors.textPrimary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(currentTemplate == template ? Color(hex: "#FFF0F5") : Color.white)
                                .overlay(
                                    Capsule().stroke(currentTemplate == template ? AppColors.primaryPink : Color.clear, lineWidth: 2)
                                )
                                .shadow(color: Color.black.opacity(0.06), radius: 4)
                        )
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
    }

    private var canvasCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)

            // User painted strokes
            Canvas { context, size in
                for s in strokes {
                    var path = Path()
                    guard let first = s.points.first else { continue }
                    path.move(to: first)
                    for pt in s.points.dropFirst() {
                        path.addLine(to: pt)
                    }
                    context.stroke(
                        path,
                        with: .color(s.color),
                        style: StrokeStyle(lineWidth: s.width, lineCap: .round, lineJoin: .round)
                    )
                }

                if let current = currentStroke, let first = current.points.first {
                    var path = Path()
                    path.move(to: first)
                    for pt in current.points.dropFirst() {
                        path.addLine(to: pt)
                    }
                    context.stroke(
                        path,
                        with: .color(current.color),
                        style: StrokeStyle(lineWidth: current.width, lineCap: .round, lineJoin: .round)
                    )
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        if currentStroke == nil {
                            currentStroke = ColoringStroke(points: [value.location], color: selectedColor, width: brushWidth)
                            SoundManager.playPop()
                        } else {
                            currentStroke?.points.append(value.location)
                        }
                    }
                    .onEnded { _ in
                        if let s = currentStroke, !s.points.isEmpty {
                            strokes.append(s)
                            currentStroke = nil
                        }
                    }
            )

            // High Detail Vector Outlines Overlay (Drawn on top so colors stay inside art)
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                Canvas { context, size in
                    drawTemplateOutline(context: context, w: w, h: h)
                }
            }
            .allowsHitTesting(false)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
    }

    private func drawTemplateOutline(context: GraphicsContext, w: CGFloat, h: CGFloat) {
        let cx = w * 0.5
        let cy = h * 0.5
        let scale = min(w, h) / 380.0

        context.drawLayer { ctx in
            ctx.translateBy(x: cx, y: cy)
            ctx.scaleBy(x: scale, y: scale)

            switch currentTemplate {
            case .teddy:
                drawTeddyOutline(ctx: ctx)
            case .castle:
                drawCastleOutline(ctx: ctx)
            case .dolphin:
                drawDolphinOutline(ctx: ctx)
            case .unicorn:
                drawUnicornOutline(ctx: ctx)
            }
        }
    }

    private func drawTeddyOutline(ctx: GraphicsContext) {
        let stroke = StrokeStyle(lineWidth: 4.5, lineCap: .round, lineJoin: .round)
        let strokeColor = Color(hex: "#1E293B")

        // Ears
        ctx.stroke(Path(ellipseIn: CGRect(x: -85, y: -130, width: 50, height: 50)), with: .color(strokeColor), style: stroke)
        ctx.stroke(Path(ellipseIn: CGRect(x: 35, y: -130, width: 50, height: 50)), with: .color(strokeColor), style: stroke)

        // Head
        ctx.stroke(Path(ellipseIn: CGRect(x: -70, y: -100, width: 140, height: 120)), with: .color(strokeColor), style: stroke)

        // Snout
        ctx.stroke(Path(ellipseIn: CGRect(x: -35, y: -30, width: 70, height: 45)), with: .color(strokeColor), style: stroke)
        // Nose & Smile
        var smile = Path()
        smile.move(to: CGPoint(x: -15, y: -5))
        smile.addQuadCurve(to: CGPoint(x: 15, y: -5), control: CGPoint(x: 0, y: 12))
        ctx.stroke(smile, with: .color(strokeColor), style: stroke)

        // Eyes
        ctx.fill(Path(ellipseIn: CGRect(x: -36, y: -65, width: 14, height: 20)), with: .color(strokeColor))
        ctx.fill(Path(ellipseIn: CGRect(x: 22, y: -65, width: 14, height: 20)), with: .color(strokeColor))

        // Body
        ctx.stroke(Path(ellipseIn: CGRect(x: -60, y: 15, width: 120, height: 130)), with: .color(strokeColor), style: stroke)
        // Belly patch
        ctx.stroke(Path(ellipseIn: CGRect(x: -35, y: 35, width: 70, height: 80)), with: .color(strokeColor), style: stroke)

        // Arms & Paws
        ctx.stroke(Path(ellipseIn: CGRect(x: -95, y: 35, width: 45, height: 40)), with: .color(strokeColor), style: stroke)
        ctx.stroke(Path(ellipseIn: CGRect(x: 50, y: 35, width: 45, height: 40)), with: .color(strokeColor), style: stroke)

        // Feet
        ctx.stroke(Path(ellipseIn: CGRect(x: -65, y: 130, width: 50, height: 40)), with: .color(strokeColor), style: stroke)
        ctx.stroke(Path(ellipseIn: CGRect(x: 15, y: 130, width: 50, height: 40)), with: .color(strokeColor), style: stroke)
    }

    private func drawCastleOutline(ctx: GraphicsContext) {
        let stroke = StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)
        let strokeColor = Color(hex: "#1E293B")

        // Central Keep
        ctx.stroke(Path(roundedRect: CGRect(x: -45, y: -20, width: 90, height: 160), cornerRadius: 8), with: .color(strokeColor), style: stroke)
        // Flanking Towers
        ctx.stroke(Path(roundedRect: CGRect(x: -110, y: 20, width: 55, height: 120), cornerRadius: 8), with: .color(strokeColor), style: stroke)
        ctx.stroke(Path(roundedRect: CGRect(x: 55, y: 20, width: 55, height: 120), cornerRadius: 8), with: .color(strokeColor), style: stroke)

        // Conical Roofs
        var centerRoof = Path()
        centerRoof.move(to: CGPoint(x: -55, y: -20))
        centerRoof.addLine(to: CGPoint(x: 0, y: -120))
        centerRoof.addLine(to: CGPoint(x: 55, y: -20))
        centerRoof.closeSubpath()
        ctx.stroke(centerRoof, with: .color(strokeColor), style: stroke)

        var leftRoof = Path()
        leftRoof.move(to: CGPoint(x: -115, y: 20))
        leftRoof.addLine(to: CGPoint(x: -82, y: -50))
        leftRoof.addLine(to: CGPoint(x: -50, y: 20))
        leftRoof.closeSubpath()
        ctx.stroke(leftRoof, with: .color(strokeColor), style: stroke)

        var rightRoof = Path()
        rightRoof.move(to: CGPoint(x: 50, y: 20))
        rightRoof.addLine(to: CGPoint(x: 82, y: -50))
        rightRoof.addLine(to: CGPoint(x: 115, y: 20))
        rightRoof.closeSubpath()
        ctx.stroke(rightRoof, with: .color(strokeColor), style: stroke)

        // Arched Gate & Windows
        ctx.stroke(Path(roundedRect: CGRect(x: -22, y: 75, width: 44, height: 65), cornerRadius: 18), with: .color(strokeColor), style: stroke)
        ctx.stroke(Path(roundedRect: CGRect(x: -16, y: 0, width: 32, height: 42), cornerRadius: 14), with: .color(strokeColor), style: stroke)
    }

    private func drawDolphinOutline(ctx: GraphicsContext) {
        let stroke = StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)
        let strokeColor = Color(hex: "#1E293B")

        var body = Path()
        body.move(to: CGPoint(x: -100, y: 15))
        body.addCurve(to: CGPoint(x: 20, y: -80), control1: CGPoint(x: -90, y: -60), control2: CGPoint(x: -40, y: -80))
        body.addCurve(to: CGPoint(x: 120, y: 30), control1: CGPoint(x: 70, y: -80), control2: CGPoint(x: 110, y: -20))
        body.addCurve(to: CGPoint(x: -100, y: 15), control1: CGPoint(x: 50, y: 70), control2: CGPoint(x: -40, y: 70))
        ctx.stroke(body, with: .color(strokeColor), style: stroke)

        // Dorsal fin
        var fin = Path()
        fin.move(to: CGPoint(x: 0, y: -78))
        fin.addCurve(to: CGPoint(x: 10, y: -130), control1: CGPoint(x: -5, y: -105), control2: CGPoint(x: 0, y: -125))
        fin.addCurve(to: CGPoint(x: 35, y: -70), control1: CGPoint(x: 25, y: -110), control2: CGPoint(x: 30, y: -85))
        ctx.stroke(fin, with: .color(strokeColor), style: stroke)

        // Eye & Smile
        ctx.fill(Path(ellipseIn: CGRect(x: -65, y: -30, width: 12, height: 16)), with: .color(strokeColor))
        var smile = Path()
        smile.move(to: CGPoint(x: -95, y: -5))
        smile.addQuadCurve(to: CGPoint(x: -65, y: -5), control: CGPoint(x: -80, y: 8))
        ctx.stroke(smile, with: .color(strokeColor), style: stroke)

        // Water Splash Waves Below
        var wave = Path()
        wave.move(to: CGPoint(x: -120, y: 90))
        wave.addCurve(to: CGPoint(x: 120, y: 90), control1: CGPoint(x: -40, y: 60), control2: CGPoint(x: 40, y: 120))
        ctx.stroke(wave, with: .color(strokeColor), style: stroke)
    }

    private func drawUnicornOutline(ctx: GraphicsContext) {
        let stroke = StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)
        let strokeColor = Color(hex: "#1E293B")

        // Head & Muzzle
        var head = Path()
        head.move(to: CGPoint(x: -70, y: -40))
        head.addCurve(to: CGPoint(x: 30, y: -80), control1: CGPoint(x: -50, y: -85), control2: CGPoint(x: -10, y: -85))
        head.addLine(to: CGPoint(x: 50, y: 20))
        head.addCurve(to: CGPoint(x: -70, y: -40), control1: CGPoint(x: 10, y: 50), control2: CGPoint(x: -50, y: 10))
        ctx.stroke(head, with: .color(strokeColor), style: stroke)

        // Magic Twisted Horn
        var horn = Path()
        horn.move(to: CGPoint(x: 5, y: -82))
        horn.addLine(to: CGPoint(x: 45, y: -155))
        horn.addLine(to: CGPoint(x: 25, y: -78))
        horn.closeSubpath()
        ctx.stroke(horn, with: .color(strokeColor), style: stroke)

        // Cute Anime Eye with Lashes
        ctx.fill(Path(ellipseIn: CGRect(x: -15, y: -50, width: 16, height: 22)), with: .color(strokeColor))
        var lashes = Path()
        lashes.move(to: CGPoint(x: -15, y: -50))
        lashes.addLine(to: CGPoint(x: -24, y: -58))
        ctx.stroke(lashes, with: .color(strokeColor), style: stroke)

        // Flowing Mane Curls
        var mane = Path()
        mane.move(to: CGPoint(x: 20, y: -75))
        mane.addCurve(to: CGPoint(x: 85, y: -30), control1: CGPoint(x: 60, y: -80), control2: CGPoint(x: 80, y: -50))
        mane.addCurve(to: CGPoint(x: 40, y: 35), control1: CGPoint(x: 80, y: 0), control2: CGPoint(x: 65, y: 25))
        ctx.stroke(mane, with: .color(strokeColor), style: stroke)
    }

    private var bottomToolbox: some View {
        VStack(spacing: 10) {
            // Palette Grid
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(palette, id: \.self) { c in
                        Circle()
                            .fill(c)
                            .frame(width: 36, height: 36)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: selectedColor == c ? 3.5 : 1)
                                    .shadow(color: Color.black.opacity(0.2), radius: 2)
                            )
                            .scaleEffect(selectedColor == c ? 1.15 : 1.0)
                            .onTapGesture {
                                SoundManager.playClick()
                                selectedColor = c
                            }
                    }
                }
                .padding(.horizontal, 16)
            }

            // Brush Width Slider & Quick Actions
            HStack(spacing: 14) {
                // Brush indicator
                Circle()
                    .fill(selectedColor)
                    .frame(width: max(8, min(brushWidth, 32)), height: max(8, min(brushWidth, 32)))
                    .frame(width: 36, height: 36)

                Slider(value: $brushWidth, in: 8...36)
                    .accentColor(AppColors.primaryPink)

                Button {
                    SoundManager.playClick()
                    strokes.removeAll()
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(AppColors.coralRed)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color(hex: "#FFEBEE")))
                }

                Button {
                    SoundManager.playSparkle()
                    showCelebration = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "star.fill")
                        Text("Lưu Tranh")
                    }
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        Capsule()
                            .fill(AppColors.primaryPink)
                            .shadow(color: AppColors.primaryPink.opacity(0.35), radius: 6)
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .padding(.top, 6)
        .background(Color.white)
    }
}
