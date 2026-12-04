import SwiftUI

struct StarBadgeView: View {
    @ObservedObject var dataManager = GameDataManager.shared
    @State private var isPulsing = false

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "star.fill")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(AppColors.sunnyYellowDark)
                .scaleEffect(isPulsing ? 1.15 : 1.0)
                .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: isPulsing)

            Text("\(dataManager.stars)")
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundColor(AppColors.sunnyYellowDark)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(Color(hex: "#FFF9C4"))
                .overlay(
                    Capsule()
                        .stroke(AppColors.sunnyYellow, lineWidth: 2)
                )
                .shadow(color: AppColors.sunnyYellow.opacity(0.35), radius: 6, x: 0, y: 3)
        )
        .onAppear {
            isPulsing = true
        }
    }
}
