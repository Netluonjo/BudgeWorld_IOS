import SwiftUI

struct ConfettiPiece: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var color: Color
    var size: CGFloat
    var rotation: Double
    var speed: CGFloat
}

struct CelebrationOverlay: View {
    let starsReward: Int
    let onDismiss: () -> Void

    @State private var pieces: [ConfettiPiece] = []
    @State private var showDialog = false
    @State private var starScale: CGFloat = 0.2

    let colors: [Color] = [
        AppColors.primaryPink, AppColors.skyBlue, AppColors.sunnyYellow,
        AppColors.mintGreen, AppColors.lavenderPurple, AppColors.coralRed
    ]

    var body: some View {
        ZStack {
            // Semi-transparent backdrop
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture {
                    dismiss()
                }

            // Confetti Falling
            ForEach(pieces) { piece in
                Rectangle()
                    .fill(piece.color)
                    .frame(width: piece.size, height: piece.size * 1.5)
                    .rotationEffect(.degrees(piece.rotation))
                    .position(x: piece.x, y: piece.y)
            }

            // Celebration Card
            if showDialog {
                VStack(spacing: 16) {
                    // Star Icon Burst
                    ZStack {
                        Circle()
                            .fill(AppColors.yellowAmberGradient)
                            .frame(width: 86, height: 86)
                            .shadow(color: AppColors.sunnyYellow.opacity(0.6), radius: 12)

                        Image(systemName: "star.fill")
                            .font(.system(size: 46))
                            .foregroundColor(.white)
                            .scaleEffect(starScale)
                    }
                    .padding(.top, -36)

                    Text("BÉ THẬT XUẤT SẮC! 🎉")
                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                        .foregroundColor(AppColors.primaryPinkDark)

                    Text("Chúc mừng bé đã hoàn thành xuất sắc thử thách sáng tạo kỳ diệu này!")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(AppColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)

                    // Stars Reward Box
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .foregroundColor(AppColors.sunnyYellowDark)
                            .font(.system(size: 20))
                        Text("+\(starsReward) SAO THƯỞNG!")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(AppColors.sunnyYellowDark)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(Color(hex: "#FFF9C4"))
                            .overlay(Capsule().stroke(AppColors.sunnyYellow, lineWidth: 2))
                    )

                    // Continue Button
                    Button {
                        dismiss()
                    } label: {
                        Text("Tiếp Tục Chơi Nào 💖")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .fill(AppColors.primaryPink)
                                    .shadow(color: AppColors.primaryPink.opacity(0.4), radius: 8, x: 0, y: 4)
                            )
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                }
                .padding(.bottom, 24)
                .frame(maxWidth: 340)
                .background(
                    RoundedRectangle(cornerRadius: 28)
                        .fill(Color.white)
                        .shadow(color: Color.black.opacity(0.2), radius: 24, x: 0, y: 12)
                )
                .transition(.scale.combined(with: .opacity))
            }
        }
        .onAppear {
            SoundManager.playFanfare()
            GameDataManager.shared.addStars(starsReward)
            spawnConfetti()
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                showDialog = true
                starScale = 1.0
            }
        }
    }

    private func spawnConfetti() {
        let screenWidth = UIScreen.main.bounds.width
        var newPieces: [ConfettiPiece] = []
        for _ in 0..<50 {
            let piece = ConfettiPiece(
                x: CGFloat.random(in: 0...screenWidth),
                y: CGFloat.random(in: -100...0),
                color: colors.randomElement() ?? .pink,
                size: CGFloat.random(in: 8...14),
                rotation: Double.random(in: 0...360),
                speed: CGFloat.random(in: 250...450)
            )
            newPieces.append(piece)
        }
        pieces = newPieces

        // Animate falling
        withAnimation(.linear(duration: 2.5)) {
            for i in pieces.indices {
                pieces[i].y += UIScreen.main.bounds.height + 150
                pieces[i].rotation += Double.random(in: 180...720)
            }
        }
    }

    private func dismiss() {
        SoundManager.playClick()
        withAnimation {
            showDialog = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            onDismiss()
        }
    }
}
