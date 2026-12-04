import SwiftUI

struct TracingItem: Identifiable {
    let id = UUID()
    let character: String
    let name: String
    let guideDescription: String
}

struct TracingStroke {
    var points: [CGPoint] = []
    var color: Color = AppColors.primaryPink
    var width: CGFloat = 20
}

struct TracingView: View {
    @Environment(\.presentationMode) var presentationMode

    let items: [TracingItem] = [
        TracingItem(character: "A", name: "Quả Táo (Apple)", guideDescription: "Tô nét xiên trái, xiên phải rồi nét ngang"),
        TracingItem(character: "B", name: "Con Bướm (Butterfly)", guideDescription: "Kéo thẳng từ trên xuống, rồi 2 nét cong"),
        TracingItem(character: "C", name: "Con Mèo (Cat)", guideDescription: "Uốn nét cong từ phải sang trái"),
        TracingItem(character: "1", name: "Số Một (One)", guideDescription: "Nét xiên ngắn lên rồi kéo thẳng xuống"),
        TracingItem(character: "2", name: "Số Hai (Two)", guideDescription: "Vòng cung trên, xiên chéo rồi ngang"),
        TracingItem(character: "3", name: "Số Ba (Three)", guideDescription: "Hai vòng cung mềm mại liên tiếp")
    ]

    @State private var currentIndex = 0
    @State private var strokes: [TracingStroke] = []
    @State private var currentStroke: TracingStroke? = nil
    @State private var selectedColor = AppColors.primaryPink
    @State private var showCelebration = false

    let colors: [Color] = [
        AppColors.primaryPink, AppColors.skyBlue, AppColors.sunnyYellowDark,
        AppColors.mintGreenDark, AppColors.lavenderPurple, AppColors.coralRed
    ]

    var currentItem: TracingItem {
        items[currentIndex]
    }

    var body: some View {
        ZStack {
            AppColors.bgMain.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Bar
                topBar

                // Letter Title and Guidance
                guidanceHeader

                // Tracing Interactive Canvas Card
                canvasArea

                // Color Palette & Bottom Actions
                bottomControls
            }

            if showCelebration {
                CelebrationOverlay(starsReward: 10) {
                    showCelebration = false
                    nextLetter()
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
                Text("🔤 BÉ TẬP TÔ CHỮ")
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundColor(AppColors.skyBlueDark)

                Text("Tập viết & nhận biết chữ cái, con số")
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

    private var guidanceHeader: some View {
        VStack(spacing: 6) {
            HStack {
                Button {
                    prevLetter()
                } label: {
                    Image(systemName: "arrow.left.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(currentIndex > 0 ? AppColors.skyBlue : AppColors.textMuted.opacity(0.4))
                }
                .disabled(currentIndex == 0)

                Spacer()

                VStack(spacing: 2) {
                    Text(currentItem.character)
                        .font(.system(size: 40, weight: .heavy, design: .rounded))
                        .foregroundColor(AppColors.primaryPinkDark)

                    Text(currentItem.name)
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(AppColors.textPrimary)
                }

                Spacer()

                Button {
                    nextLetter()
                } label: {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(currentIndex < items.count - 1 ? AppColors.skyBlue : AppColors.textMuted.opacity(0.4))
                }
                .disabled(currentIndex == items.count - 1)
            }
            .padding(.horizontal, 24)
            .padding(.top, 10)

            Text(currentItem.guideDescription)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(AppColors.textSecondary)
                .padding(.horizontal, 16)
        }
    }

    private var canvasArea: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 6)

            // Dotted Guide Character in Center
            Text(currentItem.character)
                .font(.system(size: 230, weight: .bold, design: .rounded))
                .foregroundColor(Color.black.opacity(0.07))
                .overlay(
                    Text(currentItem.character)
                        .font(.system(size: 230, weight: .bold, design: .rounded))
                        .foregroundColor(AppColors.skyBlueLight.opacity(0.45))
                )

            // User Drawn Strokes
            Canvas { context, size in
                for stroke in strokes {
                    var path = Path()
                    guard let first = stroke.points.first else { continue }
                    path.move(to: first)
                    for pt in stroke.points.dropFirst() {
                        path.addLine(to: pt)
                    }
                    context.stroke(
                        path,
                        with: .color(stroke.color),
                        style: StrokeStyle(lineWidth: stroke.width, lineCap: .round, lineJoin: .round)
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
                            currentStroke = TracingStroke(points: [value.location], color: selectedColor, width: 22)
                            SoundManager.playPop()
                        } else {
                            currentStroke?.points.append(value.location)
                        }
                    }
                    .onEnded { _ in
                        if let s = currentStroke, !s.points.isEmpty {
                            strokes.append(s)
                            currentStroke = nil
                            SoundManager.playSparkle()

                            // If enough strokes drawn, trigger completion!
                            if strokes.count >= 2 {
                                showCelebration = true
                            }
                        }
                    }
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var bottomControls: some View {
        VStack(spacing: 12) {
            // Color Selector
            HStack(spacing: 14) {
                ForEach(colors, id: \.self) { c in
                    Circle()
                        .fill(c)
                        .frame(width: 38, height: 38)
                        .overlay(
                            Circle()
                                .stroke(Color.white, lineWidth: selectedColor == c ? 4 : 0)
                                .shadow(color: Color.black.opacity(0.2), radius: 3)
                        )
                        .scaleEffect(selectedColor == c ? 1.15 : 1.0)
                        .onTapGesture {
                            SoundManager.playClick()
                            selectedColor = c
                        }
                }
            }
            .padding(.horizontal, 16)

            // Action Buttons (Clear & Finish)
            HStack(spacing: 16) {
                Button {
                    SoundManager.playClick()
                    strokes.removeAll()
                } label: {
                    HStack {
                        Image(systemName: "arrow.counterclockwise")
                        Text("Xóa Vẽ Lại")
                    }
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(AppColors.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.08), radius: 6)
                    )
                }

                Button {
                    SoundManager.playSparkle()
                    showCelebration = true
                } label: {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Hoàn Thành ⭐")
                    }
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(AppColors.skyBlue)
                            .shadow(color: AppColors.skyBlue.opacity(0.35), radius: 6)
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .padding(.top, 6)
        .background(Color.white)
    }

    private func nextLetter() {
        SoundManager.playClick()
        if currentIndex < items.count - 1 {
            currentIndex += 1
            strokes.removeAll()
        }
    }

    private func prevLetter() {
        SoundManager.playClick()
        if currentIndex > 0 {
            currentIndex -= 1
            strokes.removeAll()
        }
    }
}
