# 🌟 Budge World: Learning & Fun (iOS Edition - SwiftUI)

Phiên bản iOS chuẩn SwiftUI dành cho Xcode, đồng bộ đầy đủ toàn bộ tính năng và đồ họa chi tiết cao cấp từ phiên bản Android!

## ✨ Tính năng nổi bật

1. **🏠 World Hub (Màn hình chính)**
   - Giao diện phong cách kẹo ngọt (Bubblegum & Pastel) trực quan cho trẻ em.
   - Thanh điểm sao thưởng (`StarBadgeView`) lưu tự động qua `UserDefaults` (`@AppStorage`).
   - Popup chúc mừng cùng pháo hoa giấy (`CelebrationOverlay`).

2. **🔤 Bé Tập Tô Chữ & Số (`TracingView`)**
   - Tập tô chữ cái (`A, B, C`) và con số (`1, 2, 3`) kèm hướng dẫn nét viết.
   - Bảng màu nét vẽ rực rỡ, phản hồi âm thanh & rung xúc giác (Haptics).

3. **🎨 Vở Tô Màu Thần Kỳ (`ColoringView`)**
   - 4 bức tranh vector nét mảnh chất lượng cao: **Gấu Teddy**, **Lâu Đài Cổ Tích**, **Cá Heo Nhảy Múa**, **Kỳ Lân Phép Thuật**.
   - Bảng 12 màu kẹo ngọt + thanh trượt chọn kích thước cọ vẽ.

4. **👗 Thời Trang Công Chúa - Design & Dress (`DressUpView` & `DressUpMannequinView`)**
   - Vẽ hoàn toàn bằng **SwiftUI Canvas** độ phân giải vô cực (vector sắc nét trên mọi màn hình Retina iPhone & iPad):
     - Nhân vật Anime Chibi với đôi mắt chuyển sắc 4 tầng, má ửng hồng lấp lánh, vòng cổ Ruby.
     - 4 bộ trang phục chi tiết: *Váy dạ hội hoàng gia*, *Siêu anh hùng ngân hà*, *Đầm cầu vồng 5 tầng*, *Yếm bò năng động*.
     - 4 kiểu tóc & vương miện: *Công chúa vàng hoa Sakura*, *Tóc bím hồng*, *Búi nâu sao vàng*, *Vương miện đá quý*.
     - 5 phụ kiện: *Đũa phép*, *Cánh bướm tiên trong suốt*, *Kính râm mắt mèo trái tim*, *Túi ngôi sao 3D*, *Không đeo*.
     - 4 kiểu giày: *Giày thủy tinh*, *Sneaker hồng*, *Bốt vàng hiệp sĩ*, *Giày Patin phát sáng*.
     - 4 cảnh nền nghệ thuật: *Lâu đài hoàng hôn*, *Đồi cầu vồng & khinh khí cầu*, *Bãi biển nhiệt đới*, *Rừng đom đóm nấm cổ tích*.
   - Hỗ trợ **chạm trực tiếp lên từng bộ phận nhân vật** để đổi đồ ngay lập tức + nút **Ngẫu nhiên**.

5. **🧸 Phòng Đồ Chơi Trong Mơ (`PlayroomView`)**
   - Khung cảnh phòng ngủ ấm cúng có cửa sổ đón nắng, rèm hồng, thảm tròn pastel và cờ dây trang trí.
   - **10 món đồ chơi tương tác kéo-thả & chạm phát âm thanh**: Gấu Teddy, Bóng đá nảy, Xe cảnh sát còi chớp đèn, Đàn phím 8 nốt nhạc, Vịt cao su, Robot xoay 360°, Tàu hỏa, Con quay, Hộp quà bất ngờ, Bóng bãi biển.
   - Nút **Tiệc Pháo Hoa 🎆** và **Dọn Dẹp 🧹** xếp gọn toàn bộ đồ chơi về vị trí cũ.

---

## 🚀 Hướng dẫn mở và chạy trên Xcode (macOS)

1. Copy toàn bộ thư mục `budgeworld_ios` sang máy Mac.
2. Nhấp đúp mở file **`BudgeWorld.xcodeproj`** bằng **Xcode 15+** (hoặc Xcode 16+).
3. Chọn thiết bị giả lập (**iPhone 15 / iPhone 16** hoặc **iPad**) trên thanh công cụ phía trên.
4. Nếu muốn chạy trên iPhone thật:
   - Chọn Project **BudgeWorld** $\to$ tab **Signing & Capabilities** $\to$ chọn **Team** (Apple ID của bạn).
   - Có thể đổi `Bundle Identifier` nếu cần (mặc định: `com.budgeworld.learningfun.ios`).
5. Nhấn **`Cmd + R`** (hoặc nút Play ▶️) để biên dịch và chạy ngay!

> **Yêu cầu hệ thống:** Xcode 15.0+, iOS 16.0+, Swift 5.9+, không cần cài đặt CocoaPods hay thư viện ngoài (100% Native SwiftUI & AVFoundation).
