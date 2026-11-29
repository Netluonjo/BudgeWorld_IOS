import SwiftUI

struct WorldHubView: View {
    @StateObject private var dataManager = GameDataManager.shared
    @State private var activeSheet: HubDestination? = nil
    @State private var isFloating = false

    enum HubDestination: Identifiable {
        case tracing
        case coloring
        case dressUp
        case playroom

        var id: Int {
            hashValue
        }
    }

    var body: some View {
        NavigationView {
            ZStack {
                // Background Gradient
                LinearGradient(
                    colors: [
                        Color(hex: "#FFF0F5"),
                        Color(hex: "#E0F7FA"),
                        Color(hex: "#FFF9FB")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Top Header Bar
                        headerBar

                        // Banner Slogan
                        welcomeBanner

                        // 4 Interactive Feature Cards Grid
                        VStack(spacing: 16) {
                            // 1. Tracing
                            FeatureCard(
                                title: "Bé Tập Tô Chữ & Số",
                                subtitle: "Khám phá chữ cái A-Z và số 1-9 ma thuật",
                                emoji: "🔤",
                                gradient: AppColors.blueCyanGradient,
                                badgeText: "HỌC TẬP"
                            ) {
                                SoundManager.playClick()
                                activeSheet = .tracing
                            }

                            // 2. Coloring Book
                            FeatureCard(
                                title: "Vở Tô Màu Thần Kỳ",
                                subtitle: "Gấu Teddy, Lâu đài, Cá heo & Kỳ lân",
                                emoji: "🎨",
                                gradient: AppColors.pinkOrangeGradient,
                                badgeText: "SÁNG TẠO"
                            ) {
                                SoundManager.playClick()
                                activeSheet = .coloring
                            }

                            // 3. Design & Dress Up
                            FeatureCard(
                                title: "Thời Trang Công Chúa",
                                subtitle: "Phối đồ dạ hội, siêu nhân & cánh tiên lộng lẫy",
                                emoji: "👗",
                                gradient: AppColors.purplePinkGradient,
                                badgeText: "HOT NHẤT"
                            ) {
                                SoundManager.playClick()
                                activeSheet = .dressUp
                            }

                            // 4. Dream Playroom
                            FeatureCard(
                                title: "Phòng Đồ Chơi Trong Mơ",
                                subtitle: "10 món đồ chơi tương tác vật lý sống động",
                                emoji: "🧸",
                                gradient: AppColors.greenLimeGradient,
                                badgeText: "TƯƠNG TÁC"
                            ) {
                                SoundManager.playClick()
                                activeSheet = .playroom
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationBarHidden(true)
            .fullScreenCover(item: $activeSheet) { destination in
                switch destination {
                case .tracing:
                    TracingView()
                case .coloring:
                    ColoringView()
                case .dressUp:
                    DressUpView()
                case .playroom:
                    PlayroomView()
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private var headerBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("🌟 BUDGE WORLD")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundColor(AppColors.primaryPinkDark)

                Text("Học Tập & Vui Chơi Kỳ Diệu")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(AppColors.textSecondary)
            }

            Spacer()

            StarBadgeView()
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }

    private var welcomeBanner: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("Chào Bé Yêu! 👋")
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)

                Text("Hôm nay bé muốn khám phá thế giới màu sắc hay trang điểm công chúa?")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.95))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()

            Text("🏰")
                .font(.system(size: 46))
                .offset(y: isFloating ? -6 : 6)
                .animation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true), value: isFloating)
                .onAppear { isFloating = true }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(AppColors.pinkOrangeGradient)
                .shadow(color: AppColors.primaryPink.opacity(0.35), radius: 12, x: 0, y: 6)
        )
        .padding(.horizontal, 16)
    }
}

struct FeatureCard: View {
    let title: String
    let subtitle: String
    let emoji: String
    let gradient: LinearGradient
    let badgeText: String
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: 16) {
                // Emoji Icon Container
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.92))
                        .frame(width: 64, height: 64)
                        .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 3)

                    Text(emoji)
                        .font(.system(size: 34))
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(badgeText)
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Color.white.opacity(0.25)))

                        Spacer()
                    }

                    Text(title)
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)

                    Text(subtitle)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.9))
                        .lineLimit(2)
                }

                Image(systemName: "chevron.right.circle.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(gradient)
                    .shadow(color: Color.black.opacity(0.12), radius: 10, x: 0, y: 5)
            )
            .scaleEffect(isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
