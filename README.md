# 👑 CrabMusic — Liquid Glass iOS Music Player

> **Tác giả:** **Crabking**  
> **Nền tảng:** iOS / iPadOS 16.0+ (`.ipa` & `.tipa` gốc viết bằng SwiftUI + AVAudioEngine + Accelerate vDSP)

**CrabMusic** là ứng dụng nghe nhạc iOS cao cấp được phát triển tỉ mỉ đến từng chi tiết nhỏ, mang ngôn ngữ thiết kế **Liquid Glass** khúc xạ ánh sáng kết hợp **13 Thế giới Nền động 60fps** (Anime Girl, Lofi Chill, Mơ Mộng, Kịch Tính & Video tùy chỉnh), bộ xử lý âm thanh phòng thu **AVAudioEngine 10-Band EQ + 8D Spatial**, đồng hồ màn hình chờ **StandBy**, lời bài hát **Karaoke .LRC**, và **Vũ trụ Quỹ đạo 3D**.

---

## ✨ Điểm Nổi Bật & Nâng Cấp Toàn Diện

### 1. Thiết Kế Quang Học **Liquid Glass** & Cảm Biến Chuyển Động
- Hiệu ứng kính mờ đa lớp khúc xạ nền động phía sau với viền phản quang **Fresnel Specular Rim** tự động chuyển dải sáng khi bạn nghiêng iPhone (**CoreMotion Gyroscope**).
- 6 bảng màu chủ đạo (*Tím mơ, Ngọc lam, Hồng đào, Nắng mật, Đỏ kịch tính, Pha lê băng*), 3 chất liệu độ sâu kính, 5 biểu tượng thương hiệu và hiệu ứng pháo sáng hạt pha lê / hoa anh đào khi thả tim.

### 2. 13 Thế Giới Nền Động 60fps (`LiveBackgroundEngine`)
- **Bộ sưu tập Anime Girl 4K**: *Góc Học Tập Lofi*, *Mưa Đêm Neon Tokyo*, *Hoàng Hôn Anh Đào Sakura*, *Trạm Không Gian Sao*, *Gió Biển Chiều Tà*.
- **Lofi Chill · Mơ Mộng · Kịch Tính**: *Quán Cà Phê Đêm Mưa*, *Phòng Thu Đĩa Than & Mèo Đen*, *Trăng Hồng Bờ Biển Đêm*, *Phố Đèn Lồng Bão Đêm (tia chớp đánh theo nhịp Bass)*, *Quỹ Đạo Tinh Vân 3D*, *Đại Dương Pha Lê*, *Lưới Điện Tử Synthwave*.
- **Nhập Video `.MP4`/`.MOV` hoặc Ảnh Cá Nhân**: Biến bất kỳ video live wallpaper nào trong Thư viện ảnh của bạn thành nền động phát lặp mượt mà, tùy chỉnh độ mờ kính, độ tối và lớp hạt mưa / hoa anh đào / sao băng phủ lên trên.

### 3. Phòng Thu Âm Thanh Audiophile (`AVAudioEngine` + `vDSP` FFT)
- **Equalizer 10 Dải Tần** (`32Hz` → `16kHz`) kéo trực tiếp cùng 9 cấu hình âm thanh (*Siêu Trầm Bass, Lofi Chill Ấm, Giọng Hát Pha Lê, Anime Sống Động, Kịch Tính Cinema...*).
- **Chế Độ Biến Âm 1 Chạm**: **Slowed + Reverb**, **Nightcore Anime**, **Vòm 8D Cinema**, **Đĩa Than Mưa Lofi**.
- **Tự Quay Đĩa 8D Không Gian** (`0 – 12 vòng/phút`), **Tốc Độ Phát** (`0.5× – 2.0×`), **Cao Độ Giọng (Pitch)** độc lập, **Reverb Thính Phòng** và **Cân Âm Lượng Thông Minh**.
- **Hòa Âm 5 Kênh Môi Trường Chill**: Pha tiếng *Mưa đêm*, *Đĩa than cổ điển*, *Lửa trại*, *Sóng biển*, *Chuông gió* phát song song dưới bất kỳ bài hát nào.
- **Hẹn Giờ Ngủ Êm Ái**: Tự động giảm dần âm lượng mượt mà trong 15 giây cuối trước khi tắt hoặc dừng khi hết bài hiện tại.

### 4. Trình Phát Đĩa Than 360°, Karaoke `.LRC` & Hệ Thống iOS Gốc
- Đầu đĩa than với **kim bạc vật lý tự gạt** lên đĩa khi phát, vòng sóng nhạc **64 dải tần FFT 360°** thời gian thực & thanh tua **Waveform 68 cột** phản hồi rung Haptics.
- **Lời Bài Hát Karaoke Đồng Bộ (`.LRC`)**: Tự cuộn chữ phát sáng theo giai điệu, chạm vào bất kỳ câu hát nào để tua ngay tới đoạn đó.
- Phát nhạc nền khi khóa máy, điều khiển trực tiếp trên **Màn hình khóa iOS, Control Center, Dynamic Island, AirPods & AirPlay**.

### 5. Đa Nguồn Nhạc, Đồng Hồ StandBy & Vũ Trụ Quỹ Đạo 3D
- **Tách Nhạc M4A Từ Video**: Chọn video từ Ảnh hoặc Tệp, tự động trích xuất âm thanh chất lượng cao kèm ảnh bìa trích từ khung hình video.
- **Nhập Tệp Âm Thanh & Link TikTok**: Hỗ trợ `MP3, M4A, WAV, FLAC, LRC`, mở trực tiếp qua AirDrop / Zalo / Tệp, và tải nhạc offline từ liên kết TikTok / URL.
- **Kho Nhạc Chào Mừng Offline**: Tích hợp bộ tổng hợp âm thanh đa nhạc cụ stereo 44.1kHz ngay trên thiết bị giúp nghe thử tức thì không cần mạng.
- **Đồng Hồ Màn Hình Chờ (StandBy)**: Hỗ trợ xoay ngang & dọc với đĩa than khổng lồ điểm 60 vạch giây phát sáng.
- **Vũ Trụ Quỹ Đạo 3D**: Vuốt xoay hệ 5 hành tinh 3D (*Yêu thích, Tâm trạng, Hành trình, Gu nhạc, Thành tích*), xem **Tổng kết tháng (Wrapped)** và **Sao lưu / Khôi phục JSON**.

---

## 📦 Tải Xuống & Cài Đặt File `.IPA`

Vào mục **[Releases](../../releases)** (hoặc tab **Actions → Build CrabMusic iOS IPA**) để tải file cài đặt:

1. **`CrabMusic-v2.0.0-Crabking.ipa`**: Dành cho **Sideloadly**, **AltStore**, **SideStore**, **ESign**, **Scarlet**, **Feather**, **GBox**, **LiveContainer**.
2. **`CrabMusic-v2.0.0-Crabking-TrollStore.ipa` / `.tipa`**: Dành cho thiết bị đã cài **TrollStore**.

---
*Thiết kế & phát triển bởi **Crabking**.*
