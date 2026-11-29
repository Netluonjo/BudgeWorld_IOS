import SwiftUI

enum BackgroundType: String, CaseIterable, Identifiable {
    case castle = "🏰 Lâu Đài Cổ Tích"
    case rainbow = "🌈 Đồi Cầu Vồng"
    case beach = "🏖️ Bãi Biển Nhiệt Đới"
    case forest = "🌲 Rừng Cây Thần Tiên"
    var id: String { rawValue }
}

enum OutfitType: String, CaseIterable, Identifiable {
    case ballGown = "✨ Dạ Hội Hồng"
    case superhero = "🦸 Siêu Anh Hùng"
    case rainbowDress = "🌈 Đầm Cầu Vồng"
    case overalls = "👖 Yếm Bò Năng Động"
    var id: String { rawValue }
}

enum HairType: String, CaseIterable, Identifiable {
    case princessBlonde = "👸 Công Chúa Vàng"
    case pinkTwintails = "🎀 Tóc Bím Hồng"
    case brownBuns = "🐻 Búi Nâu Cute"
    case crownTiara = "👑 Vương Miện Vàng"
    var id: String { rawValue }
}

enum AccessoryType: String, CaseIterable, Identifiable {
    case magicWand = "⭐ Đũa Phép"
    case fairyWings = "🧚 Cánh Bướm Tiên"
    case sunglasses = "🕶️ Kính Râm Ngầu"
    case starPurse = "👜 Túi Ngôi Sao"
    case none = "❌ Không Đeo"
    var id: String { rawValue }
}

enum ShoesType: String, CaseIterable, Identifiable {
    case glassSlippers = "💎 Giày Thủy Tinh"
    case sneakers = "👟 Sneaker Hồng"
    case goldBoots = "👢 Bốt Vàng"
    case skates = "🛼 Giày Patin"
    var id: String { rawValue }
}

enum DressUpCategory: String, CaseIterable, Identifiable {
    case outfits = "👗 Trang phục"
    case hair = "💇 Kiểu tóc"
    case accessories = "🎀 Phụ kiện"
    case shoes = "👠 Giày dép"
    case bg = "🌄 Cảnh nền"
    var id: String { rawValue }
}

struct DressUpMannequinView: View {
    @Binding var currentBackground: BackgroundType
    @Binding var currentOutfit: OutfitType
    @Binding var currentHair: HairType
    @Binding var currentAccessory: AccessoryType
    @Binding var currentShoes: ShoesType

    var onPartTapped: ((DressUpCategory) -> Void)?

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                let w = size.width
                let h = size.height
                guard w > 0, h > 0 else { return }

                // 1. Draw Scenic Painterly Background
                drawBackgroundScene(ctx: context, w: w, h: h)

                // Center coordinates for character
                let cx = w * 0.5
                let cy = h * 0.53
                let scale = (min(w, h) * 0.73) / 400.0

                context.drawLayer { charCtx in
                    charCtx.translateBy(x: cx, y: cy)
                    charCtx.scaleBy(x: scale, y: scale)

                    // 2. Wings (behind body)
                    if currentAccessory == .fairyWings {
                        drawFairyWings(ctx: charCtx)
                    }

                    // 3. Hair (Back layers)
                    drawHairBack(ctx: charCtx)

                    // 4. Superhero Cape (behind body)
                    if currentOutfit == .superhero {
                        drawSuperheroCape(ctx: charCtx)
                    }

                    // 5. Base Chibi Character & Face
                    drawBaseCharacter(ctx: charCtx)

                    // 6. Shoes
                    drawShoes(ctx: charCtx)

                    // 7. Outfit / Dress
                    drawOutfit(ctx: charCtx)

                    // 8. Hair (Front bangs, curls, tiara)
                    drawHairFront(ctx: charCtx)

                    // 9. Accessories
                    drawAccessories(ctx: charCtx)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                SpatialTapGesture()
                    .onEnded { value in
                        handleTap(at: value.location, in: geo.size)
                    }
            )
        }
    }

    private func handleTap(at pt: CGPoint, in size: CGSize) {
        let w = size.width
        let h = size.height
        guard w > 0, h > 0 else { return }

        let cx = w * 0.5
        let cy = h * 0.53
        let scale = (min(w, h) * 0.73) / 400.0

        let localX = (pt.x - cx) / scale
        let localY = (pt.y - cy) / scale

        if localY < -50 && abs(localX) <= 85 {
            cycleHair()
            onPartTapped?(.hair)
        } else if abs(localX) > 42 && localY >= -60 && localY <= 80 {
            cycleAccessory()
            onPartTapped?(.accessories)
        } else if localY >= -50 && localY <= 125 && abs(localX) <= 85 {
            cycleOutfit()
            onPartTapped?(.outfits)
        } else if localY > 125 && localY <= 200 && abs(localX) <= 60 {
            cycleShoes()
            onPartTapped?(.shoes)
        } else {
            cycleBackground()
            onPartTapped?(.bg)
        }
    }

    private func cycleHair() {
        let all = HairType.allCases
        if let idx = all.firstIndex(of: currentHair) {
            currentHair = all[(idx + 1) % all.count]
        }
    }

    private func cycleOutfit() {
        let all = OutfitType.allCases
        if let idx = all.firstIndex(of: currentOutfit) {
            currentOutfit = all[(idx + 1) % all.count]
        }
    }

    private func cycleAccessory() {
        let all = AccessoryType.allCases
        if let idx = all.firstIndex(of: currentAccessory) {
            currentAccessory = all[(idx + 1) % all.count]
        }
    }

    private func cycleShoes() {
        let all = ShoesType.allCases
        if let idx = all.firstIndex(of: currentShoes) {
            currentShoes = all[(idx + 1) % all.count]
        }
    }

    private func cycleBackground() {
        let all = BackgroundType.allCases
        if let idx = all.firstIndex(of: currentBackground) {
            currentBackground = all[(idx + 1) % all.count]
        }
    }

    // =========================================================================
    // HELPER SHAPES
    // =========================================================================
    private func drawSparkle(ctx: GraphicsContext, x: CGFloat, y: CGFloat, radius: CGFloat, color: Color) {
        let sparkle = Path { p in
            p.move(to: CGPoint(x: x, y: y - radius))
            p.addQuadCurve(to: CGPoint(x: x + radius, y: y), control: CGPoint(x: x, y: y))
            p.addQuadCurve(to: CGPoint(x: x, y: y + radius), control: CGPoint(x: x, y: y))
            p.addQuadCurve(to: CGPoint(x: x - radius, y: y), control: CGPoint(x: x, y: y))
            p.addQuadCurve(to: CGPoint(x: x, y: y - radius), control: CGPoint(x: x, y: y))
            p.closeSubpath()
        }
        ctx.fill(sparkle, with: .color(color))
        let r = radius * 0.28
        ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(.white))
    }

    private func drawStarfish(ctx: GraphicsContext, sx: CGFloat, sy: CGFloat, r: CGFloat, color: Color) {
        let star = Path { p in
            let numPoints = 5
            let angleStep = CGFloat.pi / CGFloat(numPoints)
            for i in 0..<(numPoints * 2) {
                let currR = (i % 2 == 0) ? r : r * 0.45
                let angle = CGFloat(i) * angleStep - CGFloat.pi / 2
                let x = sx + currR * cos(angle)
                let y = sy + currR * sin(angle)
                if i == 0 { p.move(to: CGPoint(x: x, y: y)) } else { p.addLine(to: CGPoint(x: x, y: y)) }
            }
            p.closeSubpath()
        }
        ctx.fill(star, with: .color(color))
        let ir = r * 0.25
        ctx.fill(Path(ellipseIn: CGRect(x: sx - ir, y: sy - ir, width: ir * 2, height: ir * 2)), with: .color(.white.opacity(0.32)))
    }

    // =========================================================================
    // 1. BACKGROUND SCENES
    // =========================================================================
    private func drawBackgroundScene(ctx: GraphicsContext, w: CGFloat, h: CGFloat) {
        let fullRect = CGRect(x: 0, y: 0, width: w, height: h)

        switch currentBackground {
        case .castle:
            let skyGrad = Gradient(stops: [
                .init(color: Color(hex: "#1A114A"), location: 0.0),
                .init(color: Color(hex: "#4A154B"), location: 0.35),
                .init(color: Color(hex: "#880E4F"), location: 0.65),
                .init(color: Color(hex: "#F48FB1"), location: 0.85),
                .init(color: Color(hex: "#FFE0B2"), location: 1.0)
            ])
            ctx.fill(Path(fullRect), with: .linearGradient(skyGrad, startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))

            // Crescent Moon & Aura
            let mx = w * 0.82, my = h * 0.14
            ctx.fill(Path(ellipseIn: CGRect(x: mx - 44, y: my - 44, width: 88, height: 88)), with: .color(Color(hex: "#FFF9C4").opacity(0.16)))
            ctx.fill(Path(ellipseIn: CGRect(x: mx - 32, y: my - 32, width: 64, height: 64)), with: .color(Color(hex: "#FFF9C4").opacity(0.32)))
            ctx.fill(Path(ellipseIn: CGRect(x: mx - 22, y: my - 22, width: 44, height: 44)), with: .color(Color(hex: "#FFFDE7")))
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.85 - 19, y: h * 0.12 - 19, width: 38, height: 38)), with: .color(Color(hex: "#1A114A")))

            // Twinkling Stars
            drawSparkle(ctx: ctx, x: w * 0.18, y: h * 0.10, radius: 12, color: Color(hex: "#FFF9C4"))
            drawSparkle(ctx: ctx, x: w * 0.38, y: h * 0.16, radius: 9, color: .white)
            drawSparkle(ctx: ctx, x: w * 0.62, y: h * 0.08, radius: 11, color: Color(hex: "#FFE082"))
            drawSparkle(ctx: ctx, x: w * 0.12, y: h * 0.28, radius: 8, color: .white)
            drawSparkle(ctx: ctx, x: w * 0.88, y: h * 0.28, radius: 10, color: Color(hex: "#FFF59D"))
            drawSparkle(ctx: ctx, x: w * 0.52, y: h * 0.24, radius: 7, color: .white)

            // Shooting Star Trail
            let shoot = Path { p in
                p.move(to: CGPoint(x: w * 0.25, y: h * 0.06))
                p.addLine(to: CGPoint(x: w * 0.45, y: h * 0.14))
            }
            ctx.stroke(
                shoot,
                with: .linearGradient(Gradient(colors: [.white, .clear]), startPoint: CGPoint(x: w * 0.25, y: h * 0.06), endPoint: CGPoint(x: w * 0.45, y: h * 0.14)),
                lineWidth: 2.5
            )

            // Distant Mountains
            let mountains = Path { p in
                p.move(to: CGPoint(x: 0, y: h * 0.62))
                p.addLine(to: CGPoint(x: w * 0.22, y: h * 0.48))
                p.addLine(to: CGPoint(x: w * 0.48, y: h * 0.58))
                p.addLine(to: CGPoint(x: w * 0.72, y: h * 0.44))
                p.addLine(to: CGPoint(x: w, y: h * 0.56))
                p.addLine(to: CGPoint(x: w, y: h))
                p.addLine(to: CGPoint(x: 0, y: h))
                p.closeSubpath()
            }
            ctx.fill(mountains, with: .color(Color(hex: "#451952")))

            // Left & Right Castle Towers
            ctx.fill(Path(roundedRect: CGRect(x: w * 0.04, y: h * 0.42, width: w * 0.22, height: h * 0.58), cornerRadius: 12), with: .color(Color(hex: "#5A189A")))
            ctx.fill(Path(roundedRect: CGRect(x: w * 0.74, y: h * 0.42, width: w * 0.22, height: h * 0.58), cornerRadius: 12), with: .color(Color(hex: "#5A189A")))

            let leftRoof = Path { p in
                p.move(to: CGPoint(x: w * 0.02, y: h * 0.42))
                p.addLine(to: CGPoint(x: w * 0.15, y: h * 0.22))
                p.addLine(to: CGPoint(x: w * 0.28, y: h * 0.42))
                p.closeSubpath()
            }
            let rightRoof = Path { p in
                p.move(to: CGPoint(x: w * 0.72, y: h * 0.42))
                p.addLine(to: CGPoint(x: w * 0.85, y: h * 0.22))
                p.addLine(to: CGPoint(x: w * 0.98, y: h * 0.42))
                p.closeSubpath()
            }
            ctx.fill(leftRoof, with: .color(Color(hex: "#7B2CBF")))
            ctx.fill(rightRoof, with: .color(Color(hex: "#7B2CBF")))

            // Flags
            let lFlag = Path { p in
                p.move(to: CGPoint(x: w * 0.15, y: h * 0.22))
                p.addLine(to: CGPoint(x: w * 0.15, y: h * 0.17))
                p.addLine(to: CGPoint(x: w * 0.21, y: h * 0.19))
                p.closeSubpath()
            }
            let rFlag = Path { p in
                p.move(to: CGPoint(x: w * 0.85, y: h * 0.22))
                p.addLine(to: CGPoint(x: w * 0.85, y: h * 0.17))
                p.addLine(to: CGPoint(x: w * 0.91, y: h * 0.19))
                p.closeSubpath()
            }
            ctx.fill(lFlag, with: .color(Color(hex: "#FFD54F")))
            ctx.fill(rFlag, with: .color(Color(hex: "#FFD54F")))

            // Glowing Castle Windows
            ctx.fill(Path(roundedRect: CGRect(x: w * 0.11, y: h * 0.50, width: w * 0.08, height: h * 0.08), cornerRadius: 14), with: .color(Color(hex: "#FFE082")))
            ctx.fill(Path(roundedRect: CGRect(x: w * 0.81, y: h * 0.50, width: w * 0.08, height: h * 0.08), cornerRadius: 14), with: .color(Color(hex: "#FFE082")))

            // Balcony Balustrade
            ctx.fill(Path(CGRect(x: 0, y: h * 0.82, width: w, height: h * 0.18)), with: .color(Color(hex: "#380E54")))
            ctx.fill(Path(CGRect(x: 0, y: h * 0.80, width: w, height: h * 0.03)), with: .color(Color(hex: "#7B2CBF")))
            let step = w / 10.0
            for i in 0...10 {
                ctx.fill(Path(roundedRect: CGRect(x: CGFloat(i) * step + 6, y: h * 0.83, width: 12, height: h * 0.11), cornerRadius: 5), with: .color(Color(hex: "#5A189A")))
            }

        case .rainbow:
            let skyGrad = Gradient(stops: [
                .init(color: Color(hex: "#80D8FF"), location: 0.0),
                .init(color: Color(hex: "#B3E5FC"), location: 0.4),
                .init(color: Color(hex: "#FFF9C4"), location: 0.75),
                .init(color: Color(hex: "#C8E6C9"), location: 1.0)
            ])
            ctx.fill(Path(fullRect), with: .linearGradient(skyGrad, startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))

            // Sun
            let sx = w * 0.16, sy = h * 0.15
            ctx.fill(Path(ellipseIn: CGRect(x: sx - 54, y: sy - 54, width: 108, height: 108)), with: .color(Color(hex: "#FFF176").opacity(0.25)))
            ctx.fill(Path(ellipseIn: CGRect(x: sx - 32, y: sy - 32, width: 64, height: 64)), with: .color(Color(hex: "#FFF176")))

            // 6-Band Rainbow Arc
            let rColors = ["#FF5252", "#FF9800", "#FFEB3B", "#4CAF50", "#00B0FF", "#7C4DFF"].map { Color(hex: $0) }
            let center = CGPoint(x: w * 0.5, y: h * 0.62)
            let baseR = min(w, h) * 0.54
            for (idx, col) in rColors.enumerated() {
                let rad = baseR - CGFloat(idx) * 11
                let arc = Path { p in
                    p.addArc(center: center, radius: rad, startAngle: .degrees(195), endAngle: .degrees(345), clockwise: false)
                }
                ctx.stroke(arc, with: .color(col), style: StrokeStyle(lineWidth: 12, lineCap: .round))
            }

            // Hot Air Balloon
            let bx = w * 0.78, by = h * 0.22
            ctx.fill(Path(ellipseIn: CGRect(x: bx - 28, y: by - 40, width: 56, height: 54)), with: .color(Color(hex: "#FF4081")))
            ctx.fill(Path(ellipseIn: CGRect(x: bx - 14, y: by - 40, width: 28, height: 54)), with: .color(Color(hex: "#FFD54F")))
            ctx.fill(Path(ellipseIn: CGRect(x: bx - 5, y: by - 40, width: 10, height: 54)), with: .color(Color(hex: "#00E5FF")))
            ctx.fill(Path(roundedRect: CGRect(x: bx - 10, y: by + 24, width: 20, height: 12), cornerRadius: 3), with: .color(Color(hex: "#8D6E63")))
            let ropes = Path { p in
                p.move(to: CGPoint(x: bx - 12, y: by + 13))
                p.addLine(to: CGPoint(x: bx - 7, y: by + 24))
                p.move(to: CGPoint(x: bx + 12, y: by + 13))
                p.addLine(to: CGPoint(x: bx + 7, y: by + 24))
            }
            ctx.stroke(ropes, with: .color(Color(hex: "#5D4037")), lineWidth: 1.8)

            // Fluffy Smiling Clouds
            drawFluffyCloud(ctx: ctx, cx: w * 0.18, cy: h * 0.65, radius: 36)
            drawFluffyCloud(ctx: ctx, cx: w * 0.82, cy: h * 0.65, radius: 36)

            // Rolling Green Hills
            ctx.fill(Path(ellipseIn: CGRect(x: -w * 0.2, y: h * 0.82, width: w * 0.9, height: h * 0.43)), with: .color(Color(hex: "#81C784")))
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.3, y: h * 0.84, width: w * 0.9, height: h * 0.41)), with: .color(Color(hex: "#4CAF50")))

            // Wildflowers
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.15 - 5, y: h * 0.90 - 5, width: 10, height: 10)), with: .color(Color(hex: "#FF4081")))
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.85 - 6, y: h * 0.92 - 6, width: 12, height: 12)), with: .color(Color(hex: "#FF4081")))
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.35 - 4, y: h * 0.93 - 4, width: 8, height: 8)), with: .color(Color(hex: "#FFD54F")))
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.70 - 5, y: h * 0.89 - 5, width: 10, height: 10)), with: .color(Color(hex: "#FFD54F")))

        case .beach:
            let sunsetGrad = Gradient(stops: [
                .init(color: Color(hex: "#7E57C2"), location: 0.0),
                .init(color: Color(hex: "#FF7043"), location: 0.45),
                .init(color: Color(hex: "#FFA726"), location: 0.75),
                .init(color: Color(hex: "#FFE082"), location: 1.0)
            ])
            ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: h * 0.58)), with: .linearGradient(sunsetGrad, startPoint: .zero, endPoint: CGPoint(x: 0, y: h * 0.58)))

            // Setting Sun
            let sunX = w * 0.35, sunY = h * 0.48
            ctx.fill(Path(ellipseIn: CGRect(x: sunX - 46, y: sunY - 46, width: 92, height: 92)), with: .color(Color(hex: "#FFD54F").opacity(0.28)))
            ctx.fill(Path(ellipseIn: CGRect(x: sunX - 28, y: sunY - 28, width: 56, height: 56)), with: .color(Color(hex: "#FFF59D")))

            // Sailboat
            let boatX = w * 0.72, boatY = h * 0.52
            let sail = Path { p in
                p.move(to: CGPoint(x: boatX, y: boatY - 24))
                p.addLine(to: CGPoint(x: boatX + 16, y: boatY - 4))
                p.addLine(to: CGPoint(x: boatX, y: boatY - 4))
                p.closeSubpath()
            }
            ctx.fill(sail, with: .color(.white))
            ctx.fill(Path(roundedRect: CGRect(x: boatX - 8, y: boatY - 4, width: 28, height: 7), cornerRadius: 3), with: .color(Color(hex: "#4E342E")))

            // Ocean
            let oceanGrad = Gradient(colors: [Color(hex: "#00ACC1"), Color(hex: "#00838F")])
            ctx.fill(Path(CGRect(x: 0, y: h * 0.55, width: w, height: h * 0.17)), with: .linearGradient(oceanGrad, startPoint: CGPoint(x: 0, y: h * 0.55), endPoint: CGPoint(x: 0, y: h * 0.72)))

            let waves = Path { p in
                p.move(to: CGPoint(x: w * 0.1, y: h * 0.60))
                p.addLine(to: CGPoint(x: w * 0.45, y: h * 0.60))
                p.move(to: CGPoint(x: w * 0.55, y: h * 0.64))
                p.addLine(to: CGPoint(x: w * 0.90, y: h * 0.64))
            }
            ctx.stroke(waves, with: .color(Color(hex: "#E0F7FA").opacity(0.55)), lineWidth: 2.5)

            // Sandy Beach
            let sandPath = Path { p in
                p.move(to: CGPoint(x: 0, y: h * 0.68))
                p.addQuadCurve(to: CGPoint(x: w, y: h * 0.68), control: CGPoint(x: w * 0.5, y: h * 0.74))
                p.addLine(to: CGPoint(x: w, y: h))
                p.addLine(to: CGPoint(x: 0, y: h))
                p.closeSubpath()
            }
            ctx.fill(sandPath, with: .linearGradient(Gradient(colors: [Color(hex: "#FFF59D"), Color(hex: "#FFD54F")]), startPoint: CGPoint(x: 0, y: h * 0.68), endPoint: CGPoint(x: 0, y: h)))

            // Palm Tree
            drawPalmTree(ctx: ctx, bx: w * 0.88, by: h * 0.75)

            // Starfish & Shell
            drawStarfish(ctx: ctx, sx: w * 0.16, sy: h * 0.88, r: 15, color: Color(hex: "#FF4081"))
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.28 - 9, y: h * 0.92 - 9, width: 18, height: 18)), with: .color(.white))
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.28 - 5, y: h * 0.92 - 5, width: 10, height: 10)), with: .color(Color(hex: "#FFCCBC")))

        case .forest:
            let forestGrad = Gradient(stops: [
                .init(color: Color(hex: "#004D40"), location: 0.0),
                .init(color: Color(hex: "#00796B"), location: 0.4),
                .init(color: Color(hex: "#1B5E20"), location: 0.75),
                .init(color: Color(hex: "#2E7D32"), location: 1.0)
            ])
            ctx.fill(Path(fullRect), with: .linearGradient(forestGrad, startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))

            // Mystical Sunbeams
            let beam1 = Path { p in
                p.move(to: CGPoint(x: w * 0.2, y: 0))
                p.addLine(to: CGPoint(x: w * 0.4, y: 0))
                p.addLine(to: CGPoint(x: w * 0.7, y: h))
                p.addLine(to: CGPoint(x: w * 0.4, y: h))
                p.closeSubpath()
            }
            let beam2 = Path { p in
                p.move(to: CGPoint(x: w * 0.6, y: 0))
                p.addLine(to: CGPoint(x: w * 0.75, y: 0))
                p.addLine(to: CGPoint(x: w * 0.95, y: h))
                p.addLine(to: CGPoint(x: w * 0.75, y: h))
                p.closeSubpath()
            }
            ctx.fill(beam1, with: .color(.white.opacity(0.1)))
            ctx.fill(beam2, with: .color(.white.opacity(0.1)))

            // Fairytale Mushrooms
            drawFairytaleMushroom(ctx: ctx, mx: w * 0.16, my: h * 0.78, scale: 1.0)
            drawFairytaleMushroom(ctx: ctx, mx: w * 0.84, my: h * 0.82, scale: 0.75)

            // Mossy Hills
            ctx.fill(Path(ellipseIn: CGRect(x: -w * 0.1, y: h * 0.85, width: w * 0.7, height: h * 0.3)), with: .color(Color(hex: "#1B5E20")))
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.4, y: h * 0.87, width: w * 0.75, height: h * 0.28)), with: .color(Color(hex: "#2E7D32")))

            // Glowing Fireflies
            drawFirefly(ctx: ctx, fx: w * 0.22, fy: h * 0.35)
            drawFirefly(ctx: ctx, fx: w * 0.75, fy: h * 0.28)
            drawFirefly(ctx: ctx, fx: w * 0.40, fy: h * 0.52)
            drawFirefly(ctx: ctx, fx: w * 0.88, fy: h * 0.62)
            drawFirefly(ctx: ctx, fx: w * 0.12, fy: h * 0.65)
        }
    }

    private func drawFluffyCloud(ctx: GraphicsContext, cx: CGFloat, cy: CGFloat, radius: CGFloat) {
        ctx.fill(Path(ellipseIn: CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)), with: .color(.white))
        let r75 = radius * 0.75
        ctx.fill(Path(ellipseIn: CGRect(x: cx - radius * 0.7 - r75, y: cy + radius * 0.1 - r75, width: r75 * 2, height: r75 * 2)), with: .color(.white))
        ctx.fill(Path(ellipseIn: CGRect(x: cx + radius * 0.7 - r75, y: cy + radius * 0.1 - r75, width: r75 * 2, height: r75 * 2)), with: .color(.white))
        ctx.fill(Path(roundedRect: CGRect(x: cx - radius * 1.35, y: cy, width: radius * 2.7, height: radius * 0.8), cornerRadius: 18), with: .color(.white))

        // Happy Cloud Eyes & Smile
        let face = Path { p in
            p.addArc(center: CGPoint(x: cx - 14, y: cy - 2), radius: 6, startAngle: .degrees(190), endAngle: .degrees(350), clockwise: false)
            p.move(to: CGPoint(x: cx + 8, y: cy - 2))
            p.addArc(center: CGPoint(x: cx + 14, y: cy - 2), radius: 6, startAngle: .degrees(190), endAngle: .degrees(350), clockwise: false)
            p.move(to: CGPoint(x: cx - 6, y: cy + 8))
            p.addQuadCurve(to: CGPoint(x: cx + 6, y: cy + 8), control: CGPoint(x: cx, y: cy + 16))
        }
        ctx.stroke(face, with: .color(Color(hex: "#455A64")), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))

        ctx.fill(Path(ellipseIn: CGRect(x: cx - 24, y: cy + 5, width: 12, height: 12)), with: .color(Color(hex: "#FF4081").opacity(0.3)))
        ctx.fill(Path(ellipseIn: CGRect(x: cx + 12, y: cy + 5, width: 12, height: 12)), with: .color(Color(hex: "#FF4081").opacity(0.3)))
    }

    private func drawPalmTree(ctx: GraphicsContext, bx: CGFloat, by: CGFloat) {
        let trunk = Path { p in
            p.move(to: CGPoint(x: bx - 10, y: by + 110))
            p.addQuadCurve(to: CGPoint(x: bx - 14, y: by - 40), control: CGPoint(x: bx - 32, y: by + 45))
            p.addLine(to: CGPoint(x: bx + 4, y: by - 40))
            p.addQuadCurve(to: CGPoint(x: bx + 10, y: by + 110), control: CGPoint(x: bx - 12, y: by + 45))
            p.closeSubpath()
        }
        ctx.fill(trunk, with: .color(Color(hex: "#8D6E63")))

        // Coconuts
        ctx.fill(Path(ellipseIn: CGRect(x: bx - 18, y: by - 44, width: 16, height: 16)), with: .color(Color(hex: "#5D4037")))
        ctx.fill(Path(ellipseIn: CGRect(x: bx - 8, y: by - 46, width: 15, height: 15)), with: .color(Color(hex: "#5D4037")))

        // Fronds
        let frondCols = [Color(hex: "#2E7D32"), Color(hex: "#43A047")]
        let angles: [Double] = [-140, -80, -20, 40, 90]
        for (i, deg) in angles.enumerated() {
            ctx.drawLayer { leafCtx in
                leafCtx.translateBy(x: bx - 6, y: by - 42)
                leafCtx.rotate(by: .degrees(deg))
                let leaf = Path { p in
                    p.move(to: .zero)
                    p.addQuadCurve(to: CGPoint(x: 86, y: 0), control: CGPoint(x: 42, y: -26))
                    p.addQuadCurve(to: .zero, control: CGPoint(x: 42, y: 14))
                    p.closeSubpath()
                }
                leafCtx.fill(leaf, with: .color(frondCols[i % 2]))
            }
        }
    }

    private func drawFairytaleMushroom(ctx: GraphicsContext, mx: CGFloat, my: CGFloat, scale: CGFloat) {
        ctx.drawLayer { mCtx in
            mCtx.translateBy(x: mx, y: my)
            mCtx.scaleBy(x: scale, y: scale)

            let stem = Path { p in
                p.move(to: CGPoint(x: -16, y: 46))
                p.addQuadCurve(to: CGPoint(x: -12, y: -8), control: CGPoint(x: -10, y: 0))
                p.addLine(to: CGPoint(x: 12, y: -8))
                p.addQuadCurve(to: CGPoint(x: 16, y: 46), control: CGPoint(x: 10, y: 0))
                p.closeSubpath()
            }
            mCtx.fill(stem, with: .color(Color(hex: "#FFF8E1")))
            mCtx.fill(Path(ellipseIn: CGRect(x: -34, y: -14, width: 68, height: 18)), with: .color(Color(hex: "#FFE082")))

            let cap = Path { p in
                p.move(to: CGPoint(x: -40, y: 0))
                p.addQuadCurve(to: CGPoint(x: 40, y: 0), control: CGPoint(x: 0, y: -60))
                p.closeSubpath()
            }
            mCtx.fill(cap, with: .color(Color(hex: "#E53935")))

            // White Polka Dots
            mCtx.fill(Path(ellipseIn: CGRect(x: -7, y: -36, width: 14, height: 14)), with: .color(.white))
            mCtx.fill(Path(ellipseIn: CGRect(x: -28, y: -24, width: 12, height: 12)), with: .color(.white))
            mCtx.fill(Path(ellipseIn: CGRect(x: 15, y: -22, width: 12, height: 12)), with: .color(.white))
            mCtx.fill(Path(ellipseIn: CGRect(x: -14, y: -14, width: 9, height: 9)), with: .color(.white))
            mCtx.fill(Path(ellipseIn: CGRect(x: 8, y: -12, width: 8, height: 8)), with: .color(.white))
        }
    }

    private func drawFirefly(ctx: GraphicsContext, fx: CGFloat, fy: CGFloat) {
        ctx.fill(Path(ellipseIn: CGRect(x: fx - 16, y: fy - 16, width: 32, height: 32)), with: .color(Color(hex: "#FFEB3B").opacity(0.22)))
        ctx.fill(Path(ellipseIn: CGRect(x: fx - 9, y: fy - 9, width: 18, height: 18)), with: .color(Color(hex: "#FFF59D").opacity(0.55)))
        ctx.fill(Path(ellipseIn: CGRect(x: fx - 3.5, y: fy - 3.5, width: 7, height: 7)), with: .color(.white))
    }

    // =========================================================================
    // 2. BASE ANIME CHIBI CHARACTER
    // =========================================================================
    private func drawBaseCharacter(ctx: GraphicsContext) {
        let skin = Color(hex: "#FFE8D6")
        let shadow = Color(hex: "#F5CBA7")

        // Legs
        ctx.fill(Path(roundedRect: CGRect(x: -32, y: 85, width: 24, height: 90), cornerRadius: 12), with: .color(shadow))
        ctx.fill(Path(roundedRect: CGRect(x: 8, y: 85, width: 24, height: 90), cornerRadius: 12), with: .color(shadow))
        ctx.fill(Path(roundedRect: CGRect(x: -30, y: 82, width: 20, height: 90), cornerRadius: 12), with: .color(skin))
        ctx.fill(Path(roundedRect: CGRect(x: 10, y: 82, width: 20, height: 90), cornerRadius: 12), with: .color(skin))

        // Knee blush
        ctx.fill(Path(ellipseIn: CGRect(x: -28, y: 117, width: 16, height: 16)), with: .color(Color(hex: "#FF8A80").opacity(0.25)))
        ctx.fill(Path(ellipseIn: CGRect(x: 12, y: 117, width: 16, height: 16)), with: .color(Color(hex: "#FF8A80").opacity(0.25)))

        // Arms
        ctx.fill(Path(roundedRect: CGRect(x: -74, y: -38, width: 30, height: 90), cornerRadius: 14), with: .color(shadow))
        ctx.fill(Path(roundedRect: CGRect(x: 44, y: -38, width: 30, height: 90), cornerRadius: 14), with: .color(shadow))
        ctx.fill(Path(roundedRect: CGRect(x: -72, y: -40, width: 26, height: 90), cornerRadius: 14), with: .color(skin))
        ctx.fill(Path(roundedRect: CGRect(x: 46, y: -40, width: 26, height: 90), cornerRadius: 14), with: .color(skin))

        // Gold Charm Bracelet
        ctx.fill(Path(ellipseIn: CGRect(x: -62, y: 38, width: 8, height: 8)), with: .color(Color(hex: "#FFD54F")))
        ctx.fill(Path(ellipseIn: CGRect(x: -61, y: 43, width: 6, height: 6)), with: .color(Color(hex: "#FF4081")))

        // Torso & Neck
        ctx.fill(Path(roundedRect: CGRect(x: -44, y: -48, width: 88, height: 138), cornerRadius: 22), with: .color(skin))
        ctx.fill(Path(roundedRect: CGRect(x: -16, y: -65, width: 32, height: 25), cornerRadius: 8), with: .color(skin))

        // Pearl Choker Necklace & Ruby Pendant
        let choker = Path { p in
            p.addArc(center: CGPoint(x: 0, y: -52), radius: 13, startAngle: .degrees(15), endAngle: .degrees(165), clockwise: false)
        }
        ctx.stroke(choker, with: .color(Color(hex: "#FF80AB")), lineWidth: 3)
        ctx.fill(Path(ellipseIn: CGRect(x: -4, y: -48, width: 8, height: 8)), with: .color(Color(hex: "#FFD54F")))
        ctx.fill(Path(ellipseIn: CGRect(x: -2.5, y: -46.5, width: 5, height: 5)), with: .color(Color(hex: "#E91E63")))

        // Ears & Gold Stud Earrings
        ctx.fill(Path(ellipseIn: CGRect(x: -68, y: -118, width: 24, height: 24)), with: .color(skin))
        ctx.fill(Path(ellipseIn: CGRect(x: 44, y: -118, width: 24, height: 24)), with: .color(skin))
        ctx.fill(Path(ellipseIn: CGRect(x: -59.5, y: -107.5, width: 7, height: 7)), with: .color(Color(hex: "#FFD54F")))
        ctx.fill(Path(ellipseIn: CGRect(x: 52.5, y: -107.5, width: 7, height: 7)), with: .color(Color(hex: "#FFD54F")))

        // Chibi Head & Jaw
        ctx.fill(Path(ellipseIn: CGRect(x: -58, y: -172, width: 116, height: 116)), with: .color(skin))
        let jaw = Path { p in
            p.move(to: CGPoint(x: -54, y: -110))
            p.addQuadCurve(to: CGPoint(x: 0, y: -50), control: CGPoint(x: -32, y: -52))
            p.addQuadCurve(to: CGPoint(x: 54, y: -110), control: CGPoint(x: 32, y: -52))
            p.closeSubpath()
        }
        ctx.fill(jaw, with: .color(skin))

        // Rosy Blushing Cheeks & Sparkles
        ctx.fill(Path(ellipseIn: CGRect(x: -42, y: -96, width: 24, height: 14)), with: .color(Color(hex: "#FF4081").opacity(0.33)))
        ctx.fill(Path(ellipseIn: CGRect(x: 18, y: -96, width: 24, height: 14)), with: .color(Color(hex: "#FF4081").opacity(0.33)))
        drawSparkle(ctx: ctx, x: -30, y: -89, radius: 4.5, color: .white)
        drawSparkle(ctx: ctx, x: 30, y: -89, radius: 4.5, color: .white)

        // Anime Gradient Eyes
        drawAnimeEye(ctx: ctx, eyeX: -23, isLeft: true)
        drawAnimeEye(ctx: ctx, eyeX: 23, isLeft: false)

        // Eyebrows
        let brows = Path { p in
            p.move(to: CGPoint(x: -35, y: -132))
            p.addQuadCurve(to: CGPoint(x: -12, y: -133), control: CGPoint(x: -23, y: -140))
            p.move(to: CGPoint(x: 12, y: -133))
            p.addQuadCurve(to: CGPoint(x: 35, y: -132), control: CGPoint(x: 23, y: -140))
        }
        ctx.stroke(brows, with: .color(Color(hex: "#6D4C41")), style: StrokeStyle(lineWidth: 3, lineCap: .round))

        // Cute Nose
        ctx.fill(Path(ellipseIn: CGRect(x: -2.5, y: -102.5, width: 5, height: 5)), with: .color(Color(hex: "#F48FB1")))

        // Glossy Smile
        let smile = Path { p in
            p.move(to: CGPoint(x: -12, y: -86))
            p.addQuadCurve(to: CGPoint(x: 12, y: -86), control: CGPoint(x: 0, y: -74))
        }
        ctx.stroke(smile, with: .color(Color(hex: "#E91E63")), style: StrokeStyle(lineWidth: 4, lineCap: .round))
        ctx.fill(Path(ellipseIn: CGRect(x: 1, y: -84, width: 4, height: 4)), with: .color(.white.opacity(0.55)))
    }

    private func drawAnimeEye(ctx: GraphicsContext, eyeX: CGFloat, isLeft: Bool) {
        let eyeY: CGFloat = -112
        let eyeW: CGFloat = 20
        let eyeH: CGFloat = 26

        // Sclera
        ctx.fill(Path(ellipseIn: CGRect(x: eyeX - eyeW * 0.5, y: eyeY - eyeH * 0.5, width: eyeW, height: eyeH)), with: .color(.white))

        // Royal Violet Gradient Iris
        let irisGrad = Gradient(stops: [
            .init(color: Color(hex: "#2B0938"), location: 0.0),
            .init(color: Color(hex: "#6A1B9A"), location: 0.4),
            .init(color: Color(hex: "#AB47BC"), location: 0.75),
            .init(color: Color(hex: "#E1BEE7"), location: 1.0)
        ])
        let irisRect = CGRect(x: eyeX - eyeW * 0.45, y: eyeY - eyeH * 0.48, width: eyeW * 0.9, height: eyeH * 0.96)
        ctx.fill(Path(ellipseIn: irisRect), with: .linearGradient(irisGrad, startPoint: CGPoint(x: eyeX, y: irisRect.minY), endPoint: CGPoint(x: eyeX, y: irisRect.maxY)))

        // Pupil
        ctx.fill(Path(ellipseIn: CGRect(x: eyeX - 6, y: eyeY - 5, width: 12, height: 12)), with: .color(Color(hex: "#120024")))

        // Specular Catchlights
        ctx.fill(Path(ellipseIn: CGRect(x: eyeX - 9, y: eyeY - 10.5, width: 9, height: 9)), with: .color(.white))
        ctx.fill(Path(ellipseIn: CGRect(x: eyeX + 1.5, y: eyeY + 1.5, width: 5, height: 5)), with: .color(.white))
        ctx.fill(Path(ellipseIn: CGRect(x: eyeX - 3.5, y: eyeY + 5.5, width: 3, height: 3)), with: .color(.white))

        // Upper Eyeliner & Flutter Eyelashes
        let dir: CGFloat = isLeft ? -1 : 1
        let lashes = Path { p in
            p.move(to: CGPoint(x: eyeX - eyeW * 0.52, y: eyeY - eyeH * 0.25))
            p.addQuadCurve(to: CGPoint(x: eyeX + eyeW * 0.52, y: eyeY - eyeH * 0.25), control: CGPoint(x: eyeX, y: eyeY - eyeH * 0.72))
            p.move(to: CGPoint(x: eyeX + dir * 8, y: eyeY - 11))
            p.addLine(to: CGPoint(x: eyeX + dir * 16, y: eyeY - 16))
            p.move(to: CGPoint(x: eyeX + dir * 10, y: eyeY - 7))
            p.addLine(to: CGPoint(x: eyeX + dir * 17, y: eyeY - 9))
        }
        ctx.stroke(lashes, with: .color(Color(hex: "#1A114A")), style: StrokeStyle(lineWidth: 3.8, lineCap: .round))
    }

    // =========================================================================
    // 3. OUTFITS
    // =========================================================================
    private func drawSuperheroCape(ctx: GraphicsContext) {
        let cape = Path { p in
            p.move(to: CGPoint(x: -45, y: -42))
            p.addQuadCurve(to: CGPoint(x: 45, y: -42), control: CGPoint(x: 0, y: -48))
            p.addLine(to: CGPoint(x: 82, y: 125))
            p.addQuadCurve(to: CGPoint(x: 0, y: 132), control: CGPoint(x: 40, y: 115))
            p.addQuadCurve(to: CGPoint(x: -82, y: 125), control: CGPoint(x: -40, y: 115))
            p.closeSubpath()
        }
        let capeGrad = Gradient(colors: [Color(hex: "#B71C1C"), Color(hex: "#D50000"), Color(hex: "#FF5252")])
        ctx.fill(cape, with: .linearGradient(capeGrad, startPoint: CGPoint(x: 0, y: -45), endPoint: CGPoint(x: 0, y: 130)))

        let folds = Path { p in
            p.move(to: CGPoint(x: -25, y: -35))
            p.addLine(to: CGPoint(x: -45, y: 120))
            p.move(to: CGPoint(x: 25, y: -35))
            p.addLine(to: CGPoint(x: 45, y: 120))
        }
        ctx.stroke(folds, with: .color(Color(hex: "#800000").opacity(0.38)), lineWidth: 3)
    }

    private func drawOutfit(ctx: GraphicsContext) {
        switch currentOutfit {
        case .ballGown:
            let bodice = Path { p in
                p.move(to: CGPoint(x: -44, y: -48))
                p.addQuadCurve(to: CGPoint(x: 44, y: -48), control: CGPoint(x: 0, y: -38))
                p.addLine(to: CGPoint(x: 38, y: 6))
                p.addQuadCurve(to: CGPoint(x: -38, y: 6), control: CGPoint(x: 0, y: 16))
                p.closeSubpath()
            }
            ctx.fill(bodice, with: .linearGradient(Gradient(colors: [Color(hex: "#E91E63"), Color(hex: "#880E4F")]), startPoint: CGPoint(x: 0, y: -50), endPoint: CGPoint(x: 0, y: 5)))

            // Off-shoulder ruffles
            ctx.fill(Path(ellipseIn: CGRect(x: -60, y: -48, width: 26, height: 18)), with: .color(Color(hex: "#FF80AB")))
            ctx.fill(Path(ellipseIn: CGRect(x: 34, y: -48, width: 26, height: 18)), with: .color(Color(hex: "#FF80AB")))
            ctx.fill(Path(ellipseIn: CGRect(x: -51, y: -43, width: 8, height: 8)), with: .color(.white))
            ctx.fill(Path(ellipseIn: CGRect(x: 43, y: -43, width: 8, height: 8)), with: .color(.white))

            // Gold Corset Filigree
            let filigree = Path { p in
                p.move(to: CGPoint(x: -18, y: -42)); p.addLine(to: CGPoint(x: -14, y: 8))
                p.move(to: CGPoint(x: 18, y: -42)); p.addLine(to: CGPoint(x: 14, y: 8))
                p.move(to: CGPoint(x: 0, y: -40)); p.addLine(to: CGPoint(x: 0, y: 12))
            }
            ctx.stroke(filigree, with: .color(Color(hex: "#FFD54F")), lineWidth: 2.5)

            // Underskirt Petticoat
            let under = Path { p in
                p.move(to: CGPoint(x: -40, y: 10))
                p.addLine(to: CGPoint(x: 40, y: 10))
                p.addLine(to: CGPoint(x: 88, y: 128))
                p.addQuadCurve(to: CGPoint(x: -88, y: 128), control: CGPoint(x: 0, y: 145))
                p.closeSubpath()
            }
            ctx.fill(under, with: .color(Color(hex: "#FFF0F5")))
            for step in -4...4 {
                ctx.fill(Path(ellipseIn: CGRect(x: CGFloat(step) * 20 - 12, y: 120, width: 24, height: 24)), with: .color(Color(hex: "#F8BBD0")))
            }

            // Parted Royal Drapes
            let leftDrape = Path { p in
                p.move(to: CGPoint(x: -38, y: 8))
                p.addLine(to: CGPoint(x: 0, y: 12))
                p.addQuadCurve(to: CGPoint(x: -86, y: 122), control: CGPoint(x: -30, y: 75))
                p.addQuadCurve(to: CGPoint(x: -38, y: 8), control: CGPoint(x: -95, y: 60))
                p.closeSubpath()
            }
            let rightDrape = Path { p in
                p.move(to: CGPoint(x: 38, y: 8))
                p.addLine(to: CGPoint(x: 0, y: 12))
                p.addQuadCurve(to: CGPoint(x: 86, y: 122), control: CGPoint(x: 30, y: 75))
                p.addQuadCurve(to: CGPoint(x: 38, y: 8), control: CGPoint(x: 95, y: 60))
                p.closeSubpath()
            }
            let drapeGrad = Gradient(colors: [Color(hex: "#FF4081"), Color(hex: "#AD1457")])
            ctx.fill(leftDrape, with: .linearGradient(drapeGrad, startPoint: CGPoint(x: 0, y: 10), endPoint: CGPoint(x: 0, y: 125)))
            ctx.fill(rightDrape, with: .linearGradient(drapeGrad, startPoint: CGPoint(x: 0, y: 10), endPoint: CGPoint(x: 0, y: 125)))

            // Gold Trims
            ctx.stroke(leftDrape, with: .color(Color(hex: "#FFD54F")), lineWidth: 3)
            ctx.stroke(rightDrape, with: .color(Color(hex: "#FFD54F")), lineWidth: 3)

            // Ruby Waist Brooch
            ctx.fill(Path(ellipseIn: CGRect(x: -10, y: 0, width: 20, height: 20)), with: .color(Color(hex: "#FFD54F")))
            ctx.fill(Path(ellipseIn: CGRect(x: -6, y: 4, width: 12, height: 12)), with: .color(Color(hex: "#D50000")))
            ctx.fill(Path(ellipseIn: CGRect(x: -4, y: 6, width: 4, height: 4)), with: .color(.white))

        case .superhero:
            let suitGrad = Gradient(colors: [Color(hex: "#00B0FF"), Color(hex: "#0D47A1")])
            ctx.fill(Path(roundedRect: CGRect(x: -44, y: -48, width: 88, height: 143), cornerRadius: 16), with: .linearGradient(suitGrad, startPoint: CGPoint(x: 0, y: -48), endPoint: CGPoint(x: 0, y: 95)))

            // Armor Pauldrons
            ctx.fill(Path(roundedRect: CGRect(x: -56, y: -48, width: 20, height: 18), cornerRadius: 8), with: .color(Color(hex: "#FFD54F")))
            ctx.fill(Path(roundedRect: CGRect(x: 36, y: -48, width: 20, height: 18), cornerRadius: 8), with: .color(Color(hex: "#FFD54F")))

            // Gauntlets
            ctx.fill(Path(roundedRect: CGRect(x: -72, y: 10, width: 24, height: 28), cornerRadius: 6), with: .color(Color(hex: "#FFC107")))
            ctx.fill(Path(roundedRect: CGRect(x: 48, y: 10, width: 24, height: 28), cornerRadius: 6), with: .color(Color(hex: "#FFC107")))
            ctx.fill(Path(ellipseIn: CGRect(x: -64, y: 20, width: 8, height: 8)), with: .color(Color(hex: "#00E5FF")))
            ctx.fill(Path(ellipseIn: CGRect(x: 56, y: 20, width: 8, height: 8)), with: .color(Color(hex: "#00E5FF")))

            // Utility Belt
            ctx.fill(Path(roundedRect: CGRect(x: -45, y: 32, width: 90, height: 14), cornerRadius: 6), with: .color(Color(hex: "#FFA000")))
            ctx.fill(Path(ellipseIn: CGRect(x: -30.5, y: 34.5, width: 9, height: 9)), with: .color(Color(hex: "#00E5FF")))
            ctx.fill(Path(ellipseIn: CGRect(x: 21.5, y: 34.5, width: 9, height: 9)), with: .color(Color(hex: "#00E5FF")))
            ctx.fill(Path(ellipseIn: CGRect(x: -9, y: 30, width: 18, height: 18)), with: .color(Color(hex: "#FFD54F")))
            drawSparkle(ctx: ctx, x: 0, y: 39, radius: 6, color: Color(hex: "#D50000"))

            // Chest Shield
            let shield = Path { p in
                p.move(to: CGPoint(x: 0, y: -36))
                p.addLine(to: CGPoint(x: 24, y: -22))
                p.addLine(to: CGPoint(x: 16, y: 4))
                p.addLine(to: CGPoint(x: 0, y: 18))
                p.addLine(to: CGPoint(x: -16, y: 4))
                p.addLine(to: CGPoint(x: -24, y: -22))
                p.closeSubpath()
            }
            ctx.fill(shield, with: .color(Color(hex: "#FFD54F")))
            drawStarfish(ctx: ctx, sx: 0, sy: -8, r: 12, color: Color(hex: "#D50000"))
            ctx.fill(Path(ellipseIn: CGRect(x: -4.5, y: -12.5, width: 9, height: 9)), with: .color(Color(hex: "#00E5FF")))

        case .rainbowDress:
            ctx.fill(Path(roundedRect: CGRect(x: -42, y: -48, width: 84, height: 38), cornerRadius: 12), with: .color(Color(hex: "#FFD54F")))
            drawSparkle(ctx: ctx, x: 0, y: -30, radius: 10, color: Color(hex: "#FF4081"))

            let tiers = ["#FF4081", "#FF9100", "#FFEB3B", "#00E676", "#00B0FF"].map { Color(hex: $0) }
            for (i, col) in tiers.enumerated() {
                let top = -15 + CGFloat(i) * 26
                let bot = top + 34
                let w = 46 + CGFloat(i) * 11
                let tier = Path { p in
                    p.move(to: CGPoint(x: -w, y: top))
                    p.addLine(to: CGPoint(x: w, y: top))
                    p.addQuadCurve(to: CGPoint(x: 0, y: bot - 4), control: CGPoint(x: w * 0.5, y: bot))
                    p.addQuadCurve(to: CGPoint(x: -w, y: top), control: CGPoint(x: -w * 0.5, y: bot))
                    p.closeSubpath()
                }
                ctx.fill(tier, with: .color(col))
                drawSparkle(ctx: ctx, x: -w * 0.45, y: top + 14, radius: 5, color: .white)
                drawSparkle(ctx: ctx, x: w * 0.45, y: top + 14, radius: 5, color: Color(hex: "#FFD54F"))
            }

            // Waist Bow
            let bows = Path { p in
                p.move(to: CGPoint(x: 0, y: -12)); p.addLine(to: CGPoint(x: -24, y: -22)); p.addLine(to: CGPoint(x: -24, y: -2)); p.closeSubpath()
                p.move(to: CGPoint(x: 0, y: -12)); p.addLine(to: CGPoint(x: 24, y: -22)); p.addLine(to: CGPoint(x: 24, y: -2)); p.closeSubpath()
            }
            ctx.fill(bows, with: .color(Color(hex: "#FF4081")))
            ctx.fill(Path(ellipseIn: CGRect(x: -10, y: -22, width: 20, height: 20)), with: .color(Color(hex: "#FF4081")))
            ctx.fill(Path(ellipseIn: CGRect(x: -4, y: -16, width: 8, height: 8)), with: .color(.white))

        case .overalls:
            // Striped T-Shirt
            ctx.fill(Path(roundedRect: CGRect(x: -44, y: -48, width: 88, height: 48), cornerRadius: 12), with: .color(.white))
            ctx.fill(Path(CGRect(x: -44, y: -44, width: 88, height: 6)), with: .color(Color(hex: "#FF5252")))
            ctx.fill(Path(CGRect(x: -44, y: -30, width: 88, height: 6)), with: .color(Color(hex: "#FF5252")))
            ctx.fill(Path(CGRect(x: -44, y: -16, width: 88, height: 6)), with: .color(Color(hex: "#FF5252")))

            // Denim Dungarees
            let denim = Path { p in
                p.move(to: CGPoint(x: -44, y: 0))
                p.addLine(to: CGPoint(x: 44, y: 0))
                p.addLine(to: CGPoint(x: 44, y: 115))
                p.addLine(to: CGPoint(x: 6, y: 115))
                p.addLine(to: CGPoint(x: 0, y: 85))
                p.addLine(to: CGPoint(x: -6, y: 115))
                p.addLine(to: CGPoint(x: -44, y: 115))
                p.closeSubpath()
            }
            ctx.fill(denim, with: .linearGradient(Gradient(colors: [Color(hex: "#1E88E5"), Color(hex: "#1565C0")]), startPoint: CGPoint(x: 0, y: 0), endPoint: CGPoint(x: 0, y: 115)))

            // Straps & Buckles
            ctx.fill(Path(roundedRect: CGRect(x: -38, y: -48, width: 18, height: 52), cornerRadius: 4), with: .color(Color(hex: "#1565C0")))
            ctx.fill(Path(roundedRect: CGRect(x: 20, y: -48, width: 18, height: 52), cornerRadius: 4), with: .color(Color(hex: "#1565C0")))
            ctx.fill(Path(roundedRect: CGRect(x: -39, y: -8, width: 20, height: 10), cornerRadius: 3), with: .color(Color(hex: "#FFD54F")))
            ctx.fill(Path(roundedRect: CGRect(x: 19, y: -8, width: 20, height: 10), cornerRadius: 3), with: .color(Color(hex: "#FFD54F")))

            // Chest Pocket & Heart Patch
            let pocketRect = CGRect(x: -20, y: 14, width: 40, height: 34)
            ctx.fill(Path(roundedRect: pocketRect, cornerRadius: 8), with: .color(Color(hex: "#1976D2")))
            ctx.stroke(Path(roundedRect: pocketRect.insetBy(dx: 2, dy: 2), cornerRadius: 6), with: .color(Color(hex: "#FFE082")), lineWidth: 2)

            let heart = Path { p in
                p.move(to: CGPoint(x: 0, y: 28))
                p.addCurve(to: CGPoint(x: 0, y: 44), control1: CGPoint(x: -10, y: 20), control2: CGPoint(x: -12, y: 36))
                p.addCurve(to: CGPoint(x: 0, y: 28), control1: CGPoint(x: 12, y: 36), control2: CGPoint(x: 10, y: 20))
                p.closeSubpath()
            }
            ctx.fill(heart, with: .color(Color(hex: "#FF1744")))

            // Rolled Cuffs
            ctx.fill(Path(roundedRect: CGRect(x: -44, y: 106, width: 40, height: 12), cornerRadius: 4), with: .color(Color(hex: "#42A5F5")))
            ctx.fill(Path(roundedRect: CGRect(x: 4, y: 106, width: 40, height: 12), cornerRadius: 4), with: .color(Color(hex: "#42A5F5")))
        }
    }

    // =========================================================================
    // 4. HAIRSTYLES
    // =========================================================================
    private func drawHairBack(ctx: GraphicsContext) {
        switch currentHair {
        case .princessBlonde:
            let grad = Gradient(colors: [Color(hex: "#FFD54F"), Color(hex: "#FFA000")])
            let lHair = Path { p in
                p.move(to: CGPoint(x: -45, y: -120))
                p.addQuadCurve(to: CGPoint(x: -80, y: 30), control: CGPoint(x: -85, y: -60))
                p.addQuadCurve(to: CGPoint(x: -42, y: 10), control: CGPoint(x: -60, y: 45))
                p.addQuadCurve(to: CGPoint(x: -40, y: -90), control: CGPoint(x: -50, y: -40))
                p.closeSubpath()
            }
            let rHair = Path { p in
                p.move(to: CGPoint(x: 45, y: -120))
                p.addQuadCurve(to: CGPoint(x: 80, y: 30), control: CGPoint(x: 85, y: -60))
                p.addQuadCurve(to: CGPoint(x: 42, y: 10), control: CGPoint(x: 60, y: 45))
                p.addQuadCurve(to: CGPoint(x: 40, y: -90), control: CGPoint(x: 50, y: -40))
                p.closeSubpath()
            }
            ctx.fill(lHair, with: .linearGradient(grad, startPoint: CGPoint(x: 0, y: -130), endPoint: CGPoint(x: 0, y: 30)))
            ctx.fill(rHair, with: .linearGradient(grad, startPoint: CGPoint(x: 0, y: -130), endPoint: CGPoint(x: 0, y: 30)))

        case .pinkTwintails:
            let grad = Gradient(colors: [Color(hex: "#FF80AB"), Color(hex: "#E91E63")])
            let lTail = Path { p in
                p.move(to: CGPoint(x: -55, y: -145))
                p.addCurve(to: CGPoint(x: -65, y: -10), control1: CGPoint(x: -125, y: -170), control2: CGPoint(x: -135, y: -30))
                p.addCurve(to: CGPoint(x: -55, y: -145), control1: CGPoint(x: -80, y: -60), control2: CGPoint(x: -85, y: -110))
                p.closeSubpath()
            }
            let rTail = Path { p in
                p.move(to: CGPoint(x: 55, y: -145))
                p.addCurve(to: CGPoint(x: 65, y: -10), control1: CGPoint(x: 125, y: -170), control2: CGPoint(x: 135, y: -30))
                p.addCurve(to: CGPoint(x: 55, y: -145), control1: CGPoint(x: 80, y: -60), control2: CGPoint(x: 85, y: -110))
                p.closeSubpath()
            }
            ctx.fill(lTail, with: .linearGradient(grad, startPoint: CGPoint(x: 0, y: -160), endPoint: CGPoint(x: 0, y: 0)))
            ctx.fill(rTail, with: .linearGradient(grad, startPoint: CGPoint(x: 0, y: -160), endPoint: CGPoint(x: 0, y: 0)))

            // Satin Ribbon Bows
            ctx.fill(Path(ellipseIn: CGRect(x: -69, y: -159, width: 28, height: 28)), with: .color(Color(hex: "#D50000")))
            ctx.fill(Path(ellipseIn: CGRect(x: 41, y: -159, width: 28, height: 28)), with: .color(Color(hex: "#D50000")))
            ctx.fill(Path(ellipseIn: CGRect(x: -62, y: -152, width: 14, height: 14)), with: .color(Color(hex: "#FF5252")))
            ctx.fill(Path(ellipseIn: CGRect(x: 48, y: -152, width: 14, height: 14)), with: .color(Color(hex: "#FF5252")))

        case .brownBuns:
            let grad = Gradient(colors: [Color(hex: "#8D6E63"), Color(hex: "#4E342E")])
            ctx.fill(Path(ellipseIn: CGRect(x: -90, y: -197, width: 64, height: 64)), with: .linearGradient(grad, startPoint: CGPoint(x: 0, y: -200), endPoint: CGPoint(x: 0, y: -130)))
            ctx.fill(Path(ellipseIn: CGRect(x: 26, y: -197, width: 64, height: 64)), with: .linearGradient(grad, startPoint: CGPoint(x: 0, y: -200), endPoint: CGPoint(x: 0, y: -130)))
            ctx.stroke(Path(ellipseIn: CGRect(x: -78, y: -185, width: 40, height: 40)), with: .color(Color(hex: "#A1887F")), lineWidth: 3)
            ctx.stroke(Path(ellipseIn: CGRect(x: 38, y: -185, width: 40, height: 40)), with: .color(Color(hex: "#A1887F")), lineWidth: 3)
            drawSparkle(ctx: ctx, x: -58, y: -165, radius: 10, color: Color(hex: "#FFD54F"))
            drawSparkle(ctx: ctx, x: 58, y: -165, radius: 10, color: Color(hex: "#FFD54F"))

        case .crownTiara:
            let grad = Gradient(colors: [Color(hex: "#6D4C41"), Color(hex: "#3E2723")])
            ctx.fill(Path(ellipseIn: CGRect(x: -36, y: -201, width: 72, height: 72)), with: .linearGradient(grad, startPoint: CGPoint(x: 0, y: -200), endPoint: CGPoint(x: 0, y: -130)))
        }
    }

    private func drawHairFront(ctx: GraphicsContext) {
        switch currentHair {
        case .princessBlonde:
            let bangs = Path { p in
                p.move(to: CGPoint(x: -58, y: -125))
                p.addQuadCurve(to: CGPoint(x: 58, y: -125), control: CGPoint(x: 0, y: -192))
                p.addQuadCurve(to: CGPoint(x: 25, y: -135), control: CGPoint(x: 40, y: -110))
                p.addQuadCurve(to: CGPoint(x: -25, y: -135), control: CGPoint(x: 0, y: -120))
                p.addQuadCurve(to: CGPoint(x: -58, y: -125), control: CGPoint(x: -40, y: -110))
                p.closeSubpath()
            }
            ctx.fill(bangs, with: .color(Color(hex: "#FFD54F")))

            // Halo Shine
            let shine = Path { p in
                p.addArc(center: CGPoint(x: 0, y: -145), radius: 28, startAngle: .degrees(205), endAngle: .degrees(335), clockwise: false)
            }
            ctx.stroke(shine, with: .color(Color(hex: "#FFFDE7").opacity(0.65)), style: StrokeStyle(lineWidth: 5, lineCap: .round))

            // Sakura Flower Hairpin
            let fx: CGFloat = -45, fy: CGFloat = -135
            for deg in stride(from: 0.0, to: 360.0, by: 72.0) {
                let rad = deg * .pi / 180.0
                let px = fx + 8 * CGFloat(cos(rad))
                let py = fy + 8 * CGFloat(sin(rad))
                ctx.fill(Path(ellipseIn: CGRect(x: px - 6, y: py - 6, width: 12, height: 12)), with: .color(Color(hex: "#FF4081")))
            }
            ctx.fill(Path(ellipseIn: CGRect(x: fx - 5, y: fy - 5, width: 10, height: 10)), with: .color(Color(hex: "#FFD54F")))

        case .pinkTwintails:
            let fringe = Path { p in
                p.move(to: CGPoint(x: -56, y: -125))
                p.addQuadCurve(to: CGPoint(x: 56, y: -125), control: CGPoint(x: 0, y: -190))
                p.addQuadCurve(to: CGPoint(x: 0, y: -130), control: CGPoint(x: 28, y: -118))
                p.addQuadCurve(to: CGPoint(x: -56, y: -125), control: CGPoint(x: -28, y: -118))
                p.closeSubpath()
            }
            ctx.fill(fringe, with: .color(Color(hex: "#FF4081")))
            ctx.fill(Path(roundedRect: CGRect(x: -58, y: -125, width: 10, height: 55), cornerRadius: 5), with: .color(Color(hex: "#FF4081")))
            ctx.fill(Path(roundedRect: CGRect(x: 48, y: -125, width: 10, height: 55), cornerRadius: 5), with: .color(Color(hex: "#FF4081")))

        case .brownBuns:
            let front = Path { p in
                p.move(to: CGPoint(x: -56, y: -125))
                p.addQuadCurve(to: CGPoint(x: 56, y: -125), control: CGPoint(x: 0, y: -190))
                p.addQuadCurve(to: CGPoint(x: 10, y: -140), control: CGPoint(x: 28, y: -128))
                p.addLine(to: CGPoint(x: 0, y: -132))
                p.addLine(to: CGPoint(x: -10, y: -140))
                p.addQuadCurve(to: CGPoint(x: -56, y: -125), control: CGPoint(x: -28, y: -128))
                p.closeSubpath()
            }
            ctx.fill(front, with: .color(Color(hex: "#6D4C41")))
            ctx.fill(Path(roundedRect: CGRect(x: -56, y: -125, width: 10, height: 65), cornerRadius: 5), with: .color(Color(hex: "#6D4C41")))
            ctx.fill(Path(roundedRect: CGRect(x: 46, y: -125, width: 10, height: 65), cornerRadius: 5), with: .color(Color(hex: "#6D4C41")))

        case .crownTiara:
            let updo = Path { p in
                p.move(to: CGPoint(x: -56, y: -125))
                p.addQuadCurve(to: CGPoint(x: 56, y: -125), control: CGPoint(x: 0, y: -190))
                p.addQuadCurve(to: CGPoint(x: 0, y: -134), control: CGPoint(x: 28, y: -122))
                p.addQuadCurve(to: CGPoint(x: -56, y: -125), control: CGPoint(x: -28, y: -122))
                p.closeSubpath()
            }
            ctx.fill(updo, with: .color(Color(hex: "#5D4037")))

            // Royal Filigree Golden Tiara
            let tiara = Path { p in
                p.move(to: CGPoint(x: -46, y: -162))
                p.addLine(to: CGPoint(x: -32, y: -190))
                p.addLine(to: CGPoint(x: -16, y: -172))
                p.addLine(to: CGPoint(x: 0, y: -205))
                p.addLine(to: CGPoint(x: 16, y: -172))
                p.addLine(to: CGPoint(x: 32, y: -190))
                p.addLine(to: CGPoint(x: 46, y: -162))
                p.addQuadCurve(to: CGPoint(x: -46, y: -162), control: CGPoint(x: 0, y: -156))
                p.closeSubpath()
            }
            ctx.fill(tiara, with: .linearGradient(Gradient(colors: [Color(hex: "#FFF59D"), Color(hex: "#FFA000")]), startPoint: CGPoint(x: 0, y: -205), endPoint: CGPoint(x: 0, y: -156)))

            // Faceted Ruby & Sapphires
            ctx.fill(Path(ellipseIn: CGRect(x: -8, y: -190, width: 16, height: 16)), with: .color(Color(hex: "#D50000")))
            ctx.fill(Path(ellipseIn: CGRect(x: -4.5, y: -186.5, width: 5, height: 5)), with: .color(.white))
            ctx.fill(Path(ellipseIn: CGRect(x: -33, y: -179, width: 10, height: 10)), with: .color(Color(hex: "#1565C0")))
            ctx.fill(Path(ellipseIn: CGRect(x: 23, y: -179, width: 10, height: 10)), with: .color(Color(hex: "#1565C0")))
            drawSparkle(ctx: ctx, x: 0, y: -205, radius: 9, color: .white)
        }
    }

    // =========================================================================
    // 5. ACCESSORIES & FAIRY WINGS
    // =========================================================================
    private func drawFairyWings(ctx: GraphicsContext) {
        let wingGrad = Gradient(colors: [
            Color(hex: "#80D8FF").opacity(0.72),
            Color(hex: "#B388FF").opacity(0.72),
            Color(hex: "#FF80AB").opacity(0.72)
        ])
        let wings = Path { p in
            p.move(to: CGPoint(x: -25, y: -45))
            p.addCurve(to: CGPoint(x: -40, y: 20), control1: CGPoint(x: -145, y: -160), control2: CGPoint(x: -185, y: -30))
            p.closeSubpath()
            p.move(to: CGPoint(x: -30, y: 10))
            p.addCurve(to: CGPoint(x: -20, y: 60), control1: CGPoint(x: -120, y: 20), control2: CGPoint(x: -110, y: 100))
            p.closeSubpath()

            p.move(to: CGPoint(x: 25, y: -45))
            p.addCurve(to: CGPoint(x: 40, y: 20), control1: CGPoint(x: 145, y: -160), control2: CGPoint(x: 185, y: -30))
            p.closeSubpath()
            p.move(to: CGPoint(x: 30, y: 10))
            p.addCurve(to: CGPoint(x: 20, y: 60), control1: CGPoint(x: 120, y: 20), control2: CGPoint(x: 110, y: 100))
            p.closeSubpath()
        }
        ctx.fill(wings, with: .linearGradient(wingGrad, startPoint: CGPoint(x: 0, y: -140), endPoint: CGPoint(x: 0, y: 60)))
        ctx.stroke(wings, with: .color(.white.opacity(0.6)), lineWidth: 2.8)

        drawSparkle(ctx: ctx, x: -130, y: -80, radius: 8, color: .white)
        drawSparkle(ctx: ctx, x: 130, y: -80, radius: 8, color: .white)
        drawSparkle(ctx: ctx, x: -90, y: 40, radius: 6, color: Color(hex: "#FFD54F"))
        drawSparkle(ctx: ctx, x: 90, y: 40, radius: 6, color: Color(hex: "#FFD54F"))
    }

    private func drawAccessories(ctx: GraphicsContext) {
        switch currentAccessory {
        case .magicWand:
            let staff = Path { p in
                p.move(to: CGPoint(x: 58, y: 25))
                p.addLine(to: CGPoint(x: 115, y: -70))
            }
            ctx.stroke(staff, with: .color(Color(hex: "#FFA000")), style: StrokeStyle(lineWidth: 6, lineCap: .round))
            ctx.stroke(staff, with: .color(Color(hex: "#FFD54F")), style: StrokeStyle(lineWidth: 3.5, lineCap: .round))

            let ribbon = Path { p in
                p.move(to: CGPoint(x: 115, y: -70))
                p.addQuadCurve(to: CGPoint(x: 100, y: -30), control: CGPoint(x: 130, y: -50))
                p.addQuadCurve(to: CGPoint(x: 110, y: 10), control: CGPoint(x: 80, y: -10))
            }
            ctx.stroke(ribbon, with: .color(Color(hex: "#FF4081")), style: StrokeStyle(lineWidth: 3, lineCap: .round))

            let wx: CGFloat = 115, wy: CGFloat = -70
            ctx.fill(Path(ellipseIn: CGRect(x: wx - 26, y: wy - 26, width: 52, height: 52)), with: .color(Color(hex: "#FFD54F").opacity(0.28)))
            drawSparkle(ctx: ctx, x: wx, y: wy, radius: 20, color: Color(hex: "#FFD54F"))
            drawSparkle(ctx: ctx, x: wx, y: wy, radius: 12, color: .white)
            ctx.fill(Path(ellipseIn: CGRect(x: wx - 5, y: wy - 5, width: 10, height: 10)), with: .color(Color(hex: "#FF4081")))

        case .sunglasses:
            let lHeart = Path { p in
                p.move(to: CGPoint(x: -22, y: -118))
                p.addCurve(to: CGPoint(x: -22, y: -98), control1: CGPoint(x: -35, y: -132), control2: CGPoint(x: -45, y: -108))
                p.addCurve(to: CGPoint(x: -22, y: -118), control1: CGPoint(x: 1, y: -108), control2: CGPoint(x: -9, y: -132))
                p.closeSubpath()
            }
            let rHeart = Path { p in
                p.move(to: CGPoint(x: 22, y: -118))
                p.addCurve(to: CGPoint(x: 22, y: -98), control1: CGPoint(x: 9, y: -132), control2: CGPoint(x: -1, y: -108))
                p.addCurve(to: CGPoint(x: 22, y: -118), control1: CGPoint(x: 45, y: -108), control2: CGPoint(x: 35, y: -132))
                p.closeSubpath()
            }
            let lensGrad = Gradient(colors: [Color(hex: "#C2185B"), Color(hex: "#7B1FA2")])
            ctx.fill(lHeart, with: .linearGradient(lensGrad, startPoint: CGPoint(x: 0, y: -130), endPoint: CGPoint(x: 0, y: -98)))
            ctx.fill(rHeart, with: .linearGradient(lensGrad, startPoint: CGPoint(x: 0, y: -130), endPoint: CGPoint(x: 0, y: -98)))

            ctx.stroke(lHeart, with: .color(Color(hex: "#FFD54F")), lineWidth: 3)
            ctx.stroke(rHeart, with: .color(Color(hex: "#FFD54F")), lineWidth: 3)
            let bridge = Path { p in
                p.move(to: CGPoint(x: -10, y: -115)); p.addLine(to: CGPoint(x: 10, y: -115))
            }
            ctx.stroke(bridge, with: .color(Color(hex: "#FFD54F")), lineWidth: 3)

            let gloss = Path { p in
                p.move(to: CGPoint(x: -30, y: -120)); p.addLine(to: CGPoint(x: -24, y: -106))
                p.move(to: CGPoint(x: 14, y: -120)); p.addLine(to: CGPoint(x: 20, y: -106))
            }
            ctx.stroke(gloss, with: .color(.white.opacity(0.65)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))

        case .starPurse:
            let chain = Path { p in
                p.move(to: CGPoint(x: -50, y: -30))
                p.addQuadCurve(to: CGPoint(x: -70, y: 40), control: CGPoint(x: -95, y: 0))
            }
            ctx.stroke(chain, with: .color(Color(hex: "#FFD54F")), lineWidth: 3)

            let px: CGFloat = -70, py: CGFloat = 45
            drawStarfish(ctx: ctx, sx: px, sy: py, r: 26, color: Color(hex: "#FFD54F"))
            ctx.fill(Path(ellipseIn: CGRect(x: px - 4, y: py, width: 8, height: 8)), with: .color(.white))
            ctx.fill(Path(ellipseIn: CGRect(x: px - 6, y: py + 20, width: 12, height: 12)), with: .color(Color(hex: "#FF4081")))

        case .none, .fairyWings:
            break
        }
    }

    // =========================================================================
    // 6. SHOES
    // =========================================================================
    private func drawShoes(ctx: GraphicsContext) {
        switch currentShoes {
        case .glassSlippers:
            let grad = Gradient(colors: [Color(hex: "#B3E5FC"), Color(hex: "#00B0FF")])
            let lShoe = Path { p in
                p.move(to: CGPoint(x: -32, y: 160)); p.addLine(to: CGPoint(x: -6, y: 160))
                p.addLine(to: CGPoint(x: -4, y: 178)); p.addLine(to: CGPoint(x: -38, y: 178))
                p.addQuadCurve(to: CGPoint(x: -32, y: 160), control: CGPoint(x: -44, y: 174))
                p.closeSubpath()
            }
            let rShoe = Path { p in
                p.move(to: CGPoint(x: 32, y: 160)); p.addLine(to: CGPoint(x: 6, y: 160))
                p.addLine(to: CGPoint(x: 4, y: 178)); p.addLine(to: CGPoint(x: 38, y: 178))
                p.addQuadCurve(to: CGPoint(x: 32, y: 160), control: CGPoint(x: 44, y: 174))
                p.closeSubpath()
            }
            ctx.fill(lShoe, with: .linearGradient(grad, startPoint: CGPoint(x: 0, y: 155), endPoint: CGPoint(x: 0, y: 178)))
            ctx.fill(rShoe, with: .linearGradient(grad, startPoint: CGPoint(x: 0, y: 155), endPoint: CGPoint(x: 0, y: 178)))
            drawSparkle(ctx: ctx, x: -26, y: 166, radius: 7, color: .white)
            drawSparkle(ctx: ctx, x: 26, y: 166, radius: 7, color: .white)

        case .sneakers:
            ctx.fill(Path(roundedRect: CGRect(x: -38, y: 148, width: 34, height: 26), cornerRadius: 8), with: .color(Color(hex: "#FF4081")))
            ctx.fill(Path(roundedRect: CGRect(x: 4, y: 148, width: 34, height: 26), cornerRadius: 8), with: .color(Color(hex: "#FF4081")))
            ctx.fill(Path(roundedRect: CGRect(x: -40, y: 170, width: 38, height: 9), cornerRadius: 4), with: .color(.white))
            ctx.fill(Path(roundedRect: CGRect(x: 2, y: 170, width: 38, height: 9), cornerRadius: 4), with: .color(.white))

            let laces = Path { p in
                p.move(to: CGPoint(x: -30, y: 154)); p.addLine(to: CGPoint(x: -12, y: 160))
                p.move(to: CGPoint(x: -30, y: 162)); p.addLine(to: CGPoint(x: -12, y: 156))
                p.move(to: CGPoint(x: 30, y: 154)); p.addLine(to: CGPoint(x: 12, y: 160))
                p.move(to: CGPoint(x: 30, y: 162)); p.addLine(to: CGPoint(x: 12, y: 156))
            }
            ctx.stroke(laces, with: .color(.white), lineWidth: 2.5)
            ctx.fill(Path(ellipseIn: CGRect(x: -33, y: 148, width: 10, height: 10)), with: .color(Color(hex: "#00E676")))
            ctx.fill(Path(ellipseIn: CGRect(x: 23, y: 148, width: 10, height: 10)), with: .color(Color(hex: "#00E676")))

        case .goldBoots:
            let grad = Gradient(colors: [Color(hex: "#FFD54F"), Color(hex: "#FFA000")])
            ctx.fill(Path(roundedRect: CGRect(x: -36, y: 128, width: 30, height: 50), cornerRadius: 10), with: .linearGradient(grad, startPoint: CGPoint(x: 0, y: 125), endPoint: CGPoint(x: 0, y: 178)))
            ctx.fill(Path(roundedRect: CGRect(x: 6, y: 128, width: 30, height: 50), cornerRadius: 10), with: .linearGradient(grad, startPoint: CGPoint(x: 0, y: 125), endPoint: CGPoint(x: 0, y: 178)))
            ctx.fill(Path(roundedRect: CGRect(x: -38, y: 124, width: 34, height: 16), cornerRadius: 6), with: .color(Color(hex: "#FF8F00")))
            ctx.fill(Path(roundedRect: CGRect(x: 4, y: 124, width: 34, height: 16), cornerRadius: 6), with: .color(Color(hex: "#FF8F00")))
            ctx.fill(Path(CGRect(x: -36, y: 158, width: 30, height: 5)), with: .color(Color(hex: "#FFE082")))
            ctx.fill(Path(CGRect(x: 6, y: 158, width: 30, height: 5)), with: .color(Color(hex: "#FFE082")))

        case .skates:
            ctx.fill(Path(roundedRect: CGRect(x: -36, y: 142, width: 30, height: 30), cornerRadius: 8), with: .color(Color(hex: "#7E57C2")))
            ctx.fill(Path(roundedRect: CGRect(x: 6, y: 142, width: 30, height: 30), cornerRadius: 8), with: .color(Color(hex: "#7E57C2")))

            let wings = Path { p in
                p.move(to: CGPoint(x: -36, y: 146)); p.addLine(to: CGPoint(x: -48, y: 140)); p.addLine(to: CGPoint(x: -44, y: 152)); p.closeSubpath()
                p.move(to: CGPoint(x: 36, y: 146)); p.addLine(to: CGPoint(x: 48, y: 140)); p.addLine(to: CGPoint(x: 44, y: 152)); p.closeSubpath()
            }
            ctx.fill(wings, with: .color(.white))
            ctx.fill(Path(CGRect(x: -36, y: 172, width: 30, height: 4)), with: .color(Color(hex: "#B0BEC5")))
            ctx.fill(Path(CGRect(x: 6, y: 172, width: 30, height: 4)), with: .color(Color(hex: "#B0BEC5")))

            // Neon Wheels
            ctx.fill(Path(ellipseIn: CGRect(x: -39.5, y: 175.5, width: 15, height: 15)), with: .color(Color(hex: "#FFD54F")))
            ctx.fill(Path(ellipseIn: CGRect(x: -17.5, y: 175.5, width: 15, height: 15)), with: .color(Color(hex: "#FFD54F")))
            ctx.fill(Path(ellipseIn: CGRect(x: 2.5, y: 175.5, width: 15, height: 15)), with: .color(Color(hex: "#FF4081")))
            ctx.fill(Path(ellipseIn: CGRect(x: 24.5, y: 175.5, width: 15, height: 15)), with: .color(Color(hex: "#FF4081")))
        }
    }
}
