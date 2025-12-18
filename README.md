# Offline Music Player (Flutter)
link video demo:

https://drive.google.com/file/d/1dENlmtULVD3k7c1blSlcuutUv-z1yRNv/view?usp=sharing

## Giới thiệu

Offline Music Player là một ứng dụng nghe nhạc **offline** được xây dựng bằng **Flutter**, tập trung vào các chức năng cốt lõi của một trình phát nhạc trên thiết bị Android (đã test trên Samsung).

Ứng dụng cho phép:

* Phát nhạc từ bộ nhớ cục bộ (assets)
* Quản lý danh sách bài hát và playlist
* Điều khiển phát nhạc (play / pause / next / previous / repeat)
* Hiển thị thông tin bài hát (tên bài, ca sĩ, album)
* Điều chỉnh âm lượng và tốc độ phát
* Giao diện phù hợp Safe Area, không tràn màn hình

---

## Các chức năng chính

### 1. Phát nhạc offline

* Phát nhạc từ file `.mp3` lưu trong thư mục `assets/audio`
* Hỗ trợ play / pause / next / previous
* Có thể **lặp lại bài hát** hoặc **chuyển sang bài tiếp theo**

### 2. Hiển thị thông tin bài hát

* Tên bài hát
* Tên tác giả (artist)
* Album (nếu có)
* Ảnh album (artwork), nếu không có sẽ dùng ảnh mặc định

### 3. Điều khiển âm thanh

* Tăng / giảm âm lượng
* Chọn tốc độ phát nhạc (0.75x – 2.0x)
* Thanh progress để tua bài hát

### 4. Quản lý playlist

* Tạo playlist mới
* Thêm / xóa bài hát khỏi playlist
* Đổi tên playlist
* Xóa playlist

### 5. Danh sách bài hát

* Hiển thị toàn bộ bài hát có sẵn
* Chọn bài hát bất kỳ để phát
* Reload danh sách bài hát khi cần

### 6. Giao diện

* Có **Mini Player** khi đang phát nhạc
* Màn hình **Now Playing** hiển thị chi tiết bài hát
* Giao diện tối, đơn giản, tập trung vào trải nghiệm nghe nhạc
* Tương thích Safe Area trên các thiết bị có tai thỏ / camera đục lỗ

---

## Hình ảnh minh họa

### Màn hình chính (Home Screen)

![Home Screen](assets/images/home_screen.png)

### Màn hình chi tiết bài hát (Now Playing)

![Now Playing](assets/images/detail_song.png)

---

## Cấu trúc thư mục dự án

```text
lib/
│   main.dart
│
├── models/
│   ├── playback_state_model.dart
│   ├── playlist_model.dart
│   └── song_model.dart
│
├── providers/
│   ├── audio_provider.dart
│   ├── playlist_provider.dart
│   └── theme_provider.dart
│
├── screens/
│   ├── all_songs_screen.dart
│   ├── home_screen.dart
│   ├── now_playing_screen.dart
│   ├── playlist_detail_screen.dart
│   ├── playlist_screen.dart
│   └── settings_screen.dart
│
├── services/
│   ├── audio_player_service.dart
│   ├── permission_service.dart
│   ├── playlist_service.dart
│   └── storage_service.dart
│
├── utils/
│   ├── color_extractor.dart
│   ├── constants.dart
│   ├── duration_formatter.dart
│   └── time_format.dart
│
└── widgets/
    ├── album_art.dart
    ├── marquee_text.dart
    ├── mini_player.dart
    ├── player_controls.dart
    ├── playlist_card.dart
    ├── progress_bar.dart
    └── song_tile.dart
```

---

## Thư mục assets

```text
assets/
├── audio/
│   └── sample_songs/
│       ├── anh_cu_di_di.mp3
│       ├── canh_hong_phai.mp3
│       └── don_phuong.mp3
│
└── images/
    ├── default_album_art.jpg
    ├── detail_song.png
    └── home_screen.png
```

---

---

## Cách chạy dự án

1. Clone project
2. Cài dependency:

   ```bash
   flutter pub get
   ```
3. Chạy ứng dụng:

   ```bash
   flutter run
   ```

---

## Ghi chú

* Ứng dụng được thiết kế để mở rộng thêm các tính năng như:

  * Quét nhạc từ bộ nhớ ngoài
  * Lyrics
  * Shuffle / Repeat nâng cao
  * Theme động theo màu album

---

## Tác giả

Nguyễn Văn Tiến

MSSV: 2224802010897