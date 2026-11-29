import SwiftUI

struct PlayroomToy: Identifiable {
    let id: Int
    let name: String
    let emoji: String
    let soundType: ToySoundType
    var position: CGPoint
    let homePosition: CGPoint
    var scale: CGFloat = 1.0
    var rotation: Double = 0
    var isFlashing: Bool = false
    var statusBubble: String? = nil

    enum ToySoundType {
        case giggle, bounce, siren, xylophone, quack, robot, train, spin, gift, beachBall
    }
}

struct PlayroomView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var toys: [PlayroomToy] = []
    @State private var isInitialized = false
    @State private var showPartyConfetti = false
    @State private var confettiParticles: [ConfettiPiece] = []
    @State private var xylophoneNoteIndex = 0
    @State private var showCelebration = false
    @State private var interactionsCount = 0

    let partyColors: [Color] = [
        AppColors.primaryPink, AppColors.skyBlue, AppColors.sunnyYellow,
        AppColors.mintGreen, AppColors.lavenderPurple, AppColors.coralRed
    ]

    var body: some View {
        ZStack {
            // Cozy Pastel Playroom Background
            VStack(spacing: 0) {
                topBar

                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height

                    ZStack {
                        // Room Wallpaper, Window, Curtains, Rug & Toy Chest
                        roomBackground(w: w, h: h)

                        // Interactive Draggable & Tappable Toys
                        ForEach($toys) { $toy in
                            toyItemView(toy: $toy, bounds: geo.size)
                        }

                        // Party Confetti Overlay
                        if showPartyConfetti {
                            ForEach(confettiParticles) { p in
                                Circle()
                                    .fill(p.color)
                                    .frame(width: p.size, height: p.size)
                                    .position(x: p.x, y: p.y)
                            }
                            .allowsHitTesting(false)
                        }
                    }
                    .clipped()
                    .onAppear {
                        if !isInitialized {
                            setupInitialToys(w: w, h: h)
                            isInitialized = true
                        }
                    }
                }

                bottomControls
            }
            .ignoresSafeArea(edges: .bottom)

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
                Text("🧸 PHÒNG ĐỒ CHƠI TRONG MƠ")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(AppColors.mintGreenDark)

                Text("Chạm hoặc kéo thả 10 món đồ chơi vui nhộn!")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(AppColors.textSecondary)
            }

            Spacer()

            StarBadgeView()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.white.shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3))
    }

    private func roomBackground(w: CGFloat, h: CGFloat) -> some View {
        Canvas { ctx, size in
            // Pastel Wall
            let wallRect = CGRect(x: 0, y: 0, width: w, height: h * 0.62)
            ctx.fill(Path(wallRect), with: .linearGradient(Gradient(colors: [Color(hex: "#FFF8E1"), Color(hex: "#FCE4EC")]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h * 0.62)))

            // Subtle Wallpaper Stripes
            for i in 0..<12 {
                let x = CGFloat(i) * (w / 12.0)
                ctx.fill(Path(CGRect(x: x, y: 0, width: w / 24.0, height: h * 0.62)), with: .color(.white.opacity(0.25)))
            }

            // Wooden Baseboard
            ctx.fill(Path(CGRect(x: 0, y: h * 0.60, width: w, height: 14)), with: .color(Color(hex: "#FFE0B2")))

            // Cozy Warm Floor
            let floorRect = CGRect(x: 0, y: h * 0.62, width: w, height: h * 0.38)
            ctx.fill(Path(floorRect), with: .linearGradient(Gradient(colors: [Color(hex: "#FFCC80"), Color(hex: "#FFB74D")]), startPoint: CGPoint(x: 0, y: h * 0.62), endPoint: CGPoint(x: 0, y: h)))

            // Sunlit Window in Center Wall
            let winW = min(w * 0.48, 220.0)
            let winH = min(h * 0.30, 170.0)
            let winX = (w - winW) * 0.5
            let winY = h * 0.12
            let winRect = CGRect(x: winX, y: winY, width: winW, height: winH)

            // Sky outside window
            ctx.fill(Path(roundedRect: winRect, cornerRadius: 16), with: .linearGradient(Gradient(colors: [Color(hex: "#81D4FA"), Color(hex: "#E1F5FE")]), startPoint: CGPoint(x: winX, y: winY), endPoint: CGPoint(x: winX, y: winY + winH)))
            // Sun in window
            ctx.fill(Path(ellipseIn: CGRect(x: winX + winW * 0.7, y: winY + 14, width: 28, height: 28)), with: .color(Color(hex: "#FFF176")))
            // Fluffy Cloud in window
            ctx.fill(Path(ellipseIn: CGRect(x: winX + 20, y: winY + winH * 0.45, width: 42, height: 22)), with: .color(.white))
            ctx.fill(Path(ellipseIn: CGRect(x: winX + 36, y: winY + winH * 0.36, width: 32, height: 24)), with: .color(.white))

            // Window Frame & Mullions
            ctx.stroke(Path(roundedRect: winRect, cornerRadius: 16), with: .color(.white), lineWidth: 8)
            let cross = Path { p in
                p.move(to: CGPoint(x: winX + winW * 0.5, y: winY))
                p.addLine(to: CGPoint(x: winX + winW * 0.5, y: winY + winH))
                p.move(to: CGPoint(x: winX, y: winY + winH * 0.5))
                p.addLine(to: CGPoint(x: winX + winW, y: winY + winH * 0.5))
            }
            ctx.stroke(cross, with: .color(.white), lineWidth: 5)

            // Pastel Pink Curtains
            let lCurtain = Path { p in
                p.move(to: CGPoint(x: winX - 18, y: winY - 12))
                p.addLine(to: CGPoint(x: winX + 26, y: winY - 12))
                p.addQuadCurve(to: CGPoint(x: winX - 6, y: winY + winH + 14), control: CGPoint(x: winX + 18, y: winY + winH * 0.5))
                p.addLine(to: CGPoint(x: winX - 24, y: winY + winH + 14))
                p.closeSubpath()
            }
            let rCurtain = Path { p in
                p.move(to: CGPoint(x: winX + winW + 18, y: winY - 12))
                p.addLine(to: CGPoint(x: winX + winW - 26, y: winY - 12))
                p.addQuadCurve(to: CGPoint(x: winX + winW + 6, y: winY + winH + 14), control: CGPoint(x: winX + winW - 18, y: winY + winH * 0.5))
                p.addLine(to: CGPoint(x: winX + winW + 24, y: winY + winH + 14))
                p.closeSubpath()
            }
            ctx.fill(lCurtain, with: .color(Color(hex: "#FF80AB")))
            ctx.fill(rCurtain, with: .color(Color(hex: "#FF80AB")))

            // Soft Round Pastel Floor Rug
            let rugRect = CGRect(x: w * 0.12, y: h * 0.68, width: w * 0.76, height: h * 0.24)
            ctx.fill(Path(ellipseIn: rugRect), with: .color(Color(hex: "#E1BEE7").opacity(0.85)))
            ctx.stroke(Path(ellipseIn: rugRect.insetBy(dx: 8, dy: 6)), with: .color(Color(hex: "#FFF9C4")), style: StrokeStyle(lineWidth: 4, dash: [8, 6]))

            // Wall Bunting Flags
            let flagColors = [Color(hex: "#FF4081"), Color(hex: "#FFD54F"), Color(hex: "#00B0FF"), Color(hex: "#00E676"), Color(hex: "#7C4DFF")]
            let flagStep = w / 8.0
            for i in 0..<8 {
                let fx = CGFloat(i) * flagStep
                let flag = Path { p in
                    p.move(to: CGPoint(x: fx + 4, y: 0))
                    p.addLine(to: CGPoint(x: fx + flagStep - 4, y: 0))
                    p.addLine(to: CGPoint(x: fx + flagStep * 0.5, y: 26))
                    p.closeSubpath()
                }
                ctx.fill(flag, with: .color(flagColors[i % flagColors.count]))
            }
        }
    }

    private func toyItemView(toy: Binding<PlayroomToy>, bounds: CGSize) -> some View {
        VStack(spacing: 2) {
            if let bubble = toy.wrappedValue.statusBubble {
                Text(bubble)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(AppColors.primaryPink))
                    .transition(.scale.combined(with: .opacity))
            }

            ZStack {
                if toy.wrappedValue.isFlashing {
                    Circle()
                        .fill(Color.red.opacity(0.45))
                        .frame(width: 66, height: 66)
                }

                Text(toy.wrappedValue.emoji)
                    .font(.system(size: 46))
                    .shadow(color: Color.black.opacity(0.18), radius: 5, x: 0, y: 4)
            }
            .scaleEffect(toy.wrappedValue.scale)
            .rotationEffect(.degrees(toy.wrappedValue.rotation))
        }
        .position(toy.wrappedValue.position)
        .gesture(
            DragGesture()
                .onChanged { value in
                    let clampedX = min(max(30, value.location.x), bounds.width - 30)
                    let clampedY = min(max(40, value.location.y), bounds.height - 40)
                    toy.wrappedValue.position = CGPoint(x: clampedX, y: clampedY)
                    toy.wrappedValue.scale = 1.18
                }
                .onEnded { _ in
                    SoundManager.playPop()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) {
                        toy.wrappedValue.scale = 1.0
                    }
                }
        )
        .onTapGesture {
            triggerToyAction(toy: toy)
        }
    }

    private func triggerToyAction(toy: Binding<PlayroomToy>) {
        interactionsCount += 1
        switch toy.wrappedValue.soundType {
        case .giggle:
            SoundManager.playPop()
            showBubble(for: toy, text: "Hihi! Yêu bé 🧸")
            bounce(toy: toy)
        case .bounce:
            SoundManager.playPop()
            showBubble(for: toy, text: "Boing! ⚽")
            withAnimation(.spring(response: 0.25, dampingFraction: 0.4)) {
                toy.wrappedValue.position.y = max(60, toy.wrappedValue.position.y - 45)
                toy.wrappedValue.rotation += 180
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.5)) {
                    toy.wrappedValue.position.y += 45
                }
            }
        case .siren:
            SoundManager.playSiren()
            showBubble(for: toy, text: "WEE-WOO! 🚓")
            toy.wrappedValue.isFlashing = true
            bounce(toy: toy)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                toy.wrappedValue.isFlashing = false
            }
        case .xylophone:
            let notes = ["Đồ 🎵", "Rê 🎶", "Mi 🎵", "Fa 🎶", "Sol 🎵", "La 🎶", "Si 🎵", "Đố ✨"]
            SoundManager.playXylophone(note: xylophoneNoteIndex)
            showBubble(for: toy, text: notes[xylophoneNoteIndex % notes.count])
            xylophoneNoteIndex = (xylophoneNoteIndex + 1) % notes.count
            bounce(toy: toy)
        case .quack:
            SoundManager.playWhistle()
            showBubble(for: toy, text: "Cạp Cạp! 🦆")
            bounce(toy: toy)
        case .robot:
            SoundManager.playClick()
            showBubble(for: toy, text: "Bíp Bóp! 🤖")
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                toy.wrappedValue.rotation += 360
            }
        case .train:
            SoundManager.playWhistle()
            showBubble(for: toy, text: "Tu Tu Xình Xịch! 🚂")
            bounce(toy: toy)
        case .spin:
            SoundManager.playSparkle()
            showBubble(for: toy, text: "Xoay Tít! 🪀")
            withAnimation(.easeInOut(duration: 0.7)) {
                toy.wrappedValue.rotation += 720
            }
        case .gift:
            SoundManager.playFanfare()
            showBubble(for: toy, text: "Bất Ngờ! 🎁✨")
            triggerPartyMagic()
            bounce(toy: toy)
        case .beachBall:
            SoundManager.playPop()
            showBubble(for: toy, text: "Nảy Cao! 🏐")
            bounce(toy: toy)
        }
    }

    private func bounce(toy: Binding<PlayroomToy>) {
        withAnimation(.spring(response: 0.2, dampingFraction: 0.4)) {
            toy.wrappedValue.scale = 1.32
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.55)) {
                toy.wrappedValue.scale = 1.0
            }
        }
    }

    private func showBubble(for toy: Binding<PlayroomToy>, text: String) {
        withAnimation {
            toy.wrappedValue.statusBubble = text
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
            withAnimation {
                if toy.wrappedValue.statusBubble == text {
                    toy.wrappedValue.statusBubble = nil
                }
            }
        }
    }

    private var bottomControls: some View {
        HStack(spacing: 12) {
            Button {
                SoundManager.playClick()
                cleanUpRoom()
            } label: {
                HStack(spacing: 6) {
                    Text("🧹 Dọn Dẹp")
                }
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(AppColors.skyBlueDark)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    Capsule()
                        .fill(Color(hex: "#E0F7FA"))
                        .overlay(Capsule().stroke(AppColors.skyBlue, lineWidth: 1.5))
                )
            }

            Button {
                SoundManager.playSparkle()
                triggerPartyMagic()
            } label: {
                HStack(spacing: 6) {
                    Text("🎆 Tiệc Pháo Hoa")
                }
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    Capsule()
                        .fill(AppColors.pinkOrangeGradient)
                        .shadow(color: AppColors.primaryPink.opacity(0.35), radius: 6)
                )
            }

            Button {
                showCelebration = true
            } label: {
                Image(systemName: "star.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 48, height: 48)
                    .background(Circle().fill(AppColors.sunnyYellowDark))
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 26)
        .background(Color.white.shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: -3))
    }

    private func setupInitialToys(w: CGFloat, h: CGFloat) {
        let positions: [(String, String, PlayroomToy.ToySoundType, CGFloat, CGFloat)] = [
            ("Gấu Teddy", "🧸", .giggle, 0.20, 0.72),
            ("Bóng Đá", "⚽", .bounce, 0.42, 0.80),
            ("Xe Cảnh Sát", "🚓", .siren, 0.65, 0.76),
            ("Đàn Phím Màu", "🎹", .xylophone, 0.82, 0.66),
            ("Vịt Cao Su", "🦆", .quack, 0.18, 0.56),
            ("Robot Vũ Trụ", "🤖", .robot, 0.80, 0.48),
            ("Tàu Hỏa", "🚂", .train, 0.34, 0.64),
            ("Con Quay", "🪀", .spin, 0.54, 0.65),
            ("Hộp Quà Thần Kỳ", "🎁", .gift, 0.25, 0.86),
            ("Bóng Bãi Biển", "🏐", .beachBall, 0.74, 0.87)
        ]

        toys = positions.enumerated().map { idx, item in
            let pt = CGPoint(x: w * item.3, y: h * item.4)
            return PlayroomToy(
                id: idx,
                name: item.0,
                emoji: item.1,
                soundType: item.2,
                position: pt,
                homePosition: pt
            )
        }
    }

    private func cleanUpRoom() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            for i in toys.indices {
                toys[i].position = toys[i].homePosition
                toys[i].rotation = 0
                toys[i].scale = 1.0
            }
        }
    }

    private func triggerPartyMagic() {
        let screenW = UIScreen.main.bounds.width
        var newParticles: [ConfettiPiece] = []
        for _ in 0..<45 {
            newParticles.append(
                ConfettiPiece(
                    x: CGFloat.random(in: 20...(screenW - 20)),
                    y: CGFloat.random(in: -40...80),
                    color: partyColors.randomElement() ?? .pink,
                    size: CGFloat.random(in: 8...15),
                    rotation: 0,
                    speed: 1
                )
            )
        }
        confettiParticles = newParticles
        showPartyConfetti = true

        withAnimation(.easeOut(duration: 1.8)) {
            for i in confettiParticles.indices {
                confettiParticles[i].y += CGFloat.random(in: 360...620)
                confettiParticles[i].x += CGFloat.random(in: -50...50)
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.9) {
            showPartyConfetti = false
        }
    }
}
