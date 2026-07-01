# Hướng Dẫn Cài Đặt Môi Trường Phát Triển

---

## Yêu Cầu Hệ Thống

| Công cụ | Phiên bản tối thiểu | Ghi chú |
|---------|--------------------|-|
| Flutter SDK | 3.x | Dùng Flutter stable channel |
| Dart SDK | 3.x | Đi kèm Flutter |
| Android Studio / VS Code | Mới nhất | Cài Flutter plugin |
| Android SDK | API 21 (Android 5.0) | Cho build Android |
| Xcode | 14+ | Chỉ cần nếu build iOS (Mac) |
| Python | 3.9+ | Cho AI Engine |
| Git | Mới nhất | |

---

## Phần 1: Cài Đặt Flutter App

### Bước 1 — Clone repository

```bash
git clone <repo-url>
cd stvt-app
```

### Bước 2 — Kiểm tra Flutter

```bash
flutter doctor
```

Đảm bảo không có lỗi đỏ (✗). Cài đặt những gì còn thiếu theo hướng dẫn của `flutter doctor`.

### Bước 3 — Cài dependencies

```bash
cd flutter
flutter pub get
```

### Bước 4 — Cấu hình môi trường

Mở file [flutter/lib/constants/defined.dart](../flutter/lib/constants/defined.dart):

```dart
class AppDefinitions {
  // Đổi thành "DEV" để dùng server nội bộ
  // Đổi thành "REAL" để dùng production
  static const String MODE_RUN = "DEV";
  
  // IP máy chủ nội bộ (chỉ dùng khi MODE_RUN = "DEV")
  static const String IP_SERVER = "172.27.37.89";
  
  // Tắt đi khi build production!
  static const bool DEBUG_UNLOCK_ALL = true;
}
```

### Bước 5 — Chạy ứng dụng

```bash
# Xem danh sách thiết bị có thể chạy
flutter devices

# Chạy trên thiết bị/emulator cụ thể
flutter run -d <device-id>

# Chạy trên tất cả thiết bị đang kết nối
flutter run

# Chạy web
flutter run -d chrome
```

### Bước 6 — Cấu hình Android (nếu cần)

Nếu cần chạy bản đồ Track-Asia trên Android, đảm bảo `AndroidManifest.xml` có permission:
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.CAMERA"/>
```

---

## Phần 2: Cài Đặt AI Engine (Python)

### Bước 1 — Di chuyển vào thư mục

```bash
cd ai_engine
```

### Bước 2 — Tạo virtual environment

```bash
# Windows
python -m venv venv
venv\Scripts\activate

# macOS/Linux
python3 -m venv venv
source venv/bin/activate
```

### Bước 3 — Cài dependencies

```bash
pip install -r requirements.txt
```

Nếu gặp lỗi với `ultralytics` (YOLOv8):
```bash
pip install ultralytics --upgrade
```

### Bước 4 — Tạo file môi trường

Tạo file `ai_engine/src/.env.local` (copy từ `.env.example` nếu có):

```env
# OpenAI
OPENAI_API_KEY=sk-...

# Azure OpenAI (nếu dùng)
AZURE_OPENAI_KEY=...
AZURE_OPENAI_ENDPOINT=https://...

# Google Gemini
GOOGLE_GEMINI_API_KEY=...
```

> **Lấy API keys ở đâu?** Hỏi team/người bàn giao — các keys này không được lưu trong git.

### Bước 5 — Kiểm tra model AI

Đảm bảo file model tồn tại:
```
ai_engine/models/yolov8n-cls.pt
```

Nếu thiếu, tải lại từ người bàn giao hoặc train lại theo hướng dẫn trong `ai_engine/README_FINETUNE.md`.

### Bước 6 — Chạy AI Engine

```bash
cd ai_engine/src
uvicorn main:app --host 0.0.0.0 --port 8003 --reload
```

Kiểm tra hoạt động:
```bash
curl http://localhost:8003/
# Nên trả về: {"status": "ok"} hoặc tương tự
```

### Bước 7 — Test API phân tích vân tay

```bash
curl -X POST http://localhost:8003/analyze \
  -F "file=@path/to/fingerprint.jpg"
```

---

## Phần 3: Kết Nối Flutter với AI Engine Local

Khi chạy AI Engine trên máy local và muốn Flutter kết nối:

1. Tìm IP máy tính của bạn (cùng mạng với thiết bị Android):
   ```bash
   # Windows
   ipconfig
   # Tìm dòng "IPv4 Address"
   ```

2. Cập nhật `defined.dart`:
   ```dart
   static const String MODE_RUN = "DEV";
   static const String IP_SERVER = "192.168.x.x"; // IP máy bạn
   ```

3. Đảm bảo firewall không chặn port 8003.

4. Trên Android, ứng dụng cần quyền truy cập mạng (đã có trong manifest).

---

## Phần 4: Build Cho Production

### Android APK

```bash
cd flutter

# Build APK
flutter build apk --release

# File output: flutter/build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (cho Google Play)

```bash
flutter build appbundle --release

# File output: flutter/build/app/outputs/bundle/release/app-release.aab
```

### Web

```bash
flutter build web --release --base-href /m/

# File output: flutter/build/web/
```

### Checklist trước khi build production

```
[ ] MODE_RUN = "REAL" trong defined.dart
[ ] DEBUG_UNLOCK_ALL = false trong defined.dart
[ ] APP_VERSION đã cập nhật
[ ] Signing keystore đã cấu hình (android/app/build.gradle)
[ ] flutter pub get chạy thành công
[ ] flutter analyze không có lỗi nghiêm trọng
[ ] Test trên thiết bị thật
```

---

## Troubleshooting Thường Gặp

### Flutter: "Gradle build failed"
```bash
cd flutter/android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Flutter: Camera không hoạt động trên emulator
Dùng thiết bị thật để test tính năng camera/quét vân tay.

### AI Engine: "Module not found"
```bash
pip install -r requirements.txt --upgrade
```

### AI Engine: CUDA/GPU errors
AI Engine chạy được trên CPU. Nếu có lỗi CUDA, thêm vào code:
```python
import os
os.environ["CUDA_VISIBLE_DEVICES"] = ""
```

### Bản đồ Track-Asia không hiển thị
- Kiểm tra API key trong `defined.dart`
- Kiểm tra quyền location trên thiết bị
- Xem log: `flutter run --verbose`

### Lỗi "Token expired" / Redirect về login liên tục
- Xóa app data và đăng nhập lại
- Kiểm tra `URL_API_SERVER` trỏ đúng server
