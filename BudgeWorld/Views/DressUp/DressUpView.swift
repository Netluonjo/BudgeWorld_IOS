import SwiftUI

struct DressUpView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var currentBackground: BackgroundType = .castle
    @State private var currentOutfit: OutfitType = .ballGown
    @State private var currentHair: HairType = .princessBlonde
    @State private var currentAccessory: AccessoryType = .magicWand
    @State private var currentShoes: ShoesType = .glassSlippers

    @State private var selectedCategory: DressUpCategory = .outfits
    @State private var mannequinScale: CGFloat = 1.0
    @State private var showCelebration = false

    var body: some View {
        ZStack {
            AppColors.bgMain.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Bar
                topBar

                // Interactive Mannequin Canvas Card
                DressUpMannequinView(
                    currentBackground: $currentBackground,
                    currentOutfit: $currentOutfit,
                    currentHair: $currentHair,
                    currentAccessory: $currentAccessory,
                    currentShoes: $currentShoes
                ) { tappedCategory in
                    SoundManager.playPop()
                    selectedCategory = tappedCategory
                    bounceMannequin()
                }
                .scaleEffect(mannequinScale)
                .clipShape(RoundedRectangle(cornerRadius: 26))
                .shadow(color: Color.black.opacity(0.14), radius: 12, x: 0, y: 6)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)

                // Category Chips Bar
                categoryTabsBar

                // Sub-Item Selector Bar
                subItemsBar

                // Bottom Action Buttons
                bottomActionBar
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
                Text("👗 THỜI TRANG CÔNG CHÚA")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(AppColors.primaryPinkDark)

                Text("Chạm vào nhân vật hoặc chọn đồ bên dưới")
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

    private var categoryTabsBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(DressUpCategory.allCases) { category in
                    Button {
                        SoundManager.playClick()
                        selectedCategory = category
                    } label: {
                        Text(category.rawValue)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(selectedCategory == category ? .white : AppColors.textPrimary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(
                                Capsule()
                                    .fill(selectedCategory == category ? AppColors.primaryPink : Color(hex: "#F1F5F9"))
                            )
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(Color.white)
    }

    private var subItemsBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                switch selectedCategory {
                case .outfits:
                    ForEach(OutfitType.allCases) { item in
                        optionChip(label: item.rawValue, isSelected: currentOutfit == item) {
                            currentOutfit = item
                        }
                    }
                case .hair:
                    ForEach(HairType.allCases) { item in
                        optionChip(label: item.rawValue, isSelected: currentHair == item) {
                            currentHair = item
                        }
                    }
                case .accessories:
                    ForEach(AccessoryType.allCases) { item in
                        optionChip(label: item.rawValue, isSelected: currentAccessory == item) {
                            currentAccessory = item
                        }
                    }
                case .shoes:
                    ForEach(ShoesType.allCases) { item in
                        optionChip(label: item.rawValue, isSelected: currentShoes == item) {
                            currentShoes = item
                        }
                    }
                case .bg:
                    ForEach(BackgroundType.allCases) { item in
                        optionChip(label: item.rawValue, isSelected: currentBackground == item) {
                            currentBackground = item
                        }
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
        .background(Color(hex: "#F8FAFC"))
    }

    private func optionChip(label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            SoundManager.playPop()
            action()
            bounceMannequin()
        } label: {
            Text(label)
                .font(.system(size: 14, weight: isSelected ? .bold : .medium, design: .rounded))
                .foregroundColor(isSelected ? AppColors.primaryPinkDark : AppColors.textPrimary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isSelected ? Color(hex: "#FFF9C4") : Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(isSelected ? AppColors.sunnyYellowDark : Color(hex: "#E2E8F0"), lineWidth: isSelected ? 2 : 1)
                        )
                        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                )
        }
    }

    private var bottomActionBar: some View {
        HStack(spacing: 12) {
            Button {
                SoundManager.playSparkle()
                randomizeLook()
            } label: {
                Text("Ngẫu Nhiên 🎲")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(AppColors.sunnyYellowDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(Color.white)
                            .overlay(Capsule().stroke(AppColors.sunnyYellow, lineWidth: 2))
                    )
            }

            Button {
                SoundManager.playFanfare()
                showCelebration = true
            } label: {
                Text("Lưu Phong Cách 💖")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(AppColors.primaryPink)
                            .shadow(color: AppColors.primaryPink.opacity(0.35), radius: 8, x: 0, y: 4)
                    )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white.shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: -3))
    }

    private func bounceMannequin() {
        withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) {
            mannequinScale = 0.96
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                mannequinScale = 1.0
            }
        }
    }

    private func randomizeLook() {
        currentOutfit = OutfitType.allCases.randomElement() ?? .ballGown
        currentHair = HairType.allCases.randomElement() ?? .princessBlonde
        currentAccessory = AccessoryType.allCases.randomElement() ?? .magicWand
        currentShoes = ShoesType.allCases.randomElement() ?? .glassSlippers
        currentBackground = BackgroundType.allCases.randomElement() ?? .castle
        bounceMannequin()
    }
}
