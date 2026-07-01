# Kiến Trúc Kỹ Thuật — STVT App

---

## 1. Sơ Đồ Tổng Thể

```
┌─────────────────────────────────────────────────────────────────────┐
│                         Flutter Mobile App                           │
│                                                                     │
│  ┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────────────┐ │
│  │  Client  │   │ Manager  │   │ Partner  │   │  Shared Widgets  │ │
│  │ Screens  │   │ Screens  │   │ Screens  │   │   & Components   │ │
│  └────┬─────┘   └────┬─────┘   └────┬─────┘   └──────────────────┘ │
│       │              │              │                                │
│       └──────────────┴──────────────┘                               │
│                       │                                              │
│              ┌─────────▼──────────┐                                 │
│              │    Services Layer   │                                 │
│              │  api_service.dart   │                                 │
│              │  auth_service.dart  │                                 │
│              └─────────┬──────────┘                                 │
└────────────────────────┼────────────────────────────────────────────┘
                         │ HTTP
          ┌──────────────┴──────────────┐
          │                             │
          ▼                             ▼
┌─────────────────────┐     ┌───────────────────────┐
│   AI Engine         │     │   Backend API Server   │
│   (FastAPI)         │     │   (crm.mentoredu.vn)   │
│                     │     │                        │
│  POST /analyze      │     │  Auth, CRM, Orders     │
│  YOLOv8 + OpenCV    │     │  Courses, Payments     │
│  OpenAI / Gemini    │     │  Partner Network       │
└─────────────────────┘     └───────────────────────┘
        api.stvt.ai4experts.com
```

---

## 2. Flutter App — Chi Tiết

### 2.1 State Management

Dự án dùng **hai thư viện** state management song song:

| Thư viện | Dùng ở đâu |
|----------|-----------|
| **Provider** | Auth state (AuthService), theme |
| **Riverpod** | Một số màn hình mới (courses, dashboard) |

`AuthService` là ChangeNotifier, được wrap ở `main.dart`:
```dart
ChangeNotifierProvider(create: (_) => AuthService())
```

### 2.2 Routing (go_router)

Toàn bộ route định nghĩa tại `flutter/lib/routes/app_route.dart`.

**Entry point:** `/` → `WidgetTree`
- `WidgetTree` kiểm tra token trong SharedPreferences
- Nếu có token hợp lệ: gọi API lấy thông tin user → điều hướng theo role
- Nếu không có token: → `/login`

**Pattern điều hướng:**
```dart
// Push màn hình mới (có back)
context.push(AppRoutes.fingerScanner);

// Replace (không có back)
context.go(AppRoutes.userHome);

// Với tham số
context.push(AppRoutes.orderManagement, extra: {'userId': id});
```

### 2.3 Services Layer

**`api_service.dart`** — HTTP client trung tâm:
- Tự động đính kèm token vào header `X-Xto-Access-Token`
- Phân biệt AI server vs API server
- Xử lý lỗi 401 (hết hạn token)

**`auth_service.dart`** — Quản lý xác thực:
- Lưu/đọc token từ SharedPreferences
- Kiểm tra trạng thái đăng nhập
- Đăng xuất (xóa token + điều hướng về login)

### 2.4 Model Layer

Các model chính:

| File | Mô tả |
|------|-------|
| `user.dart` | Thông tin người dùng, role |
| `analysis_result.dart` | Kết quả phân tích vân tay |
| `fingers_data.dart` | Container dữ liệu 10 ngón |
| `course.dart` | Khóa học |
| `chapter.dart` / `lesson.dart` | Chương/bài học |
| `lead.dart` / `lead_column.dart` | CRM lead (Kanban columns) |
| `order_item.dart` | Đơn hàng |
| `plan_model.dart` | Gói đăng ký/license |
| `widthdrawal_request.dart` | Yêu cầu rút tiền |
| `mobile_analytics.dart` | Dữ liệu analytics |

---

## 3. AI Engine — Chi Tiết

### 3.1 Stack kỹ thuật

```
FastAPI (web framework)
├── uvicorn (ASGI server)
├── python-multipart (nhận file upload)
└── CORS middleware (cho phép Flutter gọi)

Computer Vision Pipeline
├── OpenCV (xử lý ảnh)
├── NumPy / SciPy (tính toán số học)
├── PIL/Pillow (đọc/ghi ảnh)
└── scikit-learn (ML cơ bản)

Deep Learning
└── Ultralytics YOLOv8 (phân loại mẫu vân tay)
    Model: models/yolov8n-cls.pt

AI Language Models
├── OpenAI GPT (sinh báo cáo)
├── Azure OpenAI (aesthetic vector)
└── Google Gemini (giải thích kết quả)
```

### 3.2 Pipeline xử lý ảnh

```
Input: ảnh JPG/PNG ngón tay
    │
    ▼
fingerprint_enhance.py
    Tăng tương phản, lọc nhiễu, Gabor filter
    │
    ▼
segmentation_service.py
    Tách phần vân tay ra khỏi nền
    │
    ▼
YOLOv8 Classifier
    Phân loại: WP / WS / WI / WE / UL / AT / AS / RL
    │
    ├──▶ ridge_counter.py → Đếm số gờ vân tay
    ├──▶ find_core_and_delta.py → Tìm điểm core & delta
    └──▶ ridge_flow_map.py → Tạo bản đồ hướng gờ
    │
    ▼
openai_service.py / gemini_service.py
    Sinh giải thích ngôn ngữ tự nhiên
    │
    ▼
Output: JSON kết quả phân tích
```

### 3.3 API Endpoint

```
POST /analyze
Content-Type: multipart/form-data

Body:
  file: <image file>

Response:
{
  "type": "WP",           // loại mẫu vân tay
  "ridge_count": 14,      // số gờ
  "confidence": 0.95,     // độ tin cậy
  "analysis": {...}       // chi tiết phân tích
}
```

---

## 4. Backend API Server

Backend chạy tại `https://crm.mentoredu.vn` — đây là hệ thống **riêng biệt**, không có trong repository này.

### 4.1 Authentication

```
POST /API/auth/initToken
Body: { email, password }
Response: { token, user_info }

Header cho các request tiếp theo:
X-Xto-Access-Token: <token>
```

### 4.2 Các module chính của backend

| Module | Endpoint prefix | Mô tả |
|--------|----------------|-------|
| Auth | `/API/auth/` | Đăng nhập, OTP, refresh token |
| User | `/API/user/` | Thông tin, cập nhật profile |
| Order | `/API/order/` | Tạo, duyệt, hủy đơn hàng |
| Course | `/API/course/` | Khóa học, bài học, quiz |
| Lead | `/API/lead/` | CRM lead management |
| Partner | `/API/partner/` | Mạng lưới đối tác |
| Payment | `/API/payment/` | Thanh toán, rút tiền |
| Notification | `/API/notification/` | Thông báo push |

---

## 5. Bảo Mật

### Token Management
- Token lưu tại `SharedPreferences` (key: `xto_access_token`)
- Tất cả API call đều gửi kèm token qua header
- Khi token hết hạn (401) → tự động redirect về login

### Môi Trường
- File `.env.local` chứa API keys **không được commit** lên git
- `DEBUG_UNLOCK_ALL = true` chỉ dùng trong development — tắt khi production
- Keys nhạy cảm: OpenAI, Azure, Gemini, Track-Asia map key

---

## 6. Phụ Thuộc Quan Trọng (Flutter)

```yaml
# Routing
go_router: ^x.x.x

# State
provider: ^x.x.x
flutter_riverpod: ^x.x.x

# HTTP
http: ^x.x.x

# Camera & Image
camera: ^x.x.x
image_picker: ^x.x.x
image: ^x.x.x

# Maps
trackasia_gl: ^x.x.x
geolocator: ^x.x.x
geocoding: ^x.x.x

# Storage
shared_preferences: ^x.x.x

# UI
google_fonts: ^x.x.x
lottie: ^x.x.x

# Video
youtube_player_flutter: ^x.x.x
video_player: ^x.x.x
chewie: ^x.x.x
```

Xem phiên bản đầy đủ tại [flutter/pubspec.yaml](../flutter/pubspec.yaml).

---

## 7. Luồng Xác Thực Chi Tiết

```
App khởi động
    │
    ▼
WidgetTree.initState()
    │
    ├── Đọc token từ SharedPreferences
    │
    ├── [Không có token] ──▶ LoginScreen
    │                            │
    │                            ▼
    │                       POST /API/auth/initToken
    │                            │
    │                            ├── [Thất bại] ──▶ Hiển thị lỗi
    │                            │
    │                            └── [Thành công] ──▶ OTP Screen
    │                                                    │
    │                                                    ▼
    │                                              Xác thực OTP
    │                                                    │
    │                                                    └──▶ Lưu token
    │                                                          │
    └── [Có token] ──▶ GET /API/user/me                       │
                            │                                  │
                            ├── [401] ──▶ Xóa token ──▶ LoginScreen
                            │
                            └── [200] ──▶ Đọc role từ response
                                              │
                                              ├── Client ──▶ /userHome
                                              ├── Manager ──▶ /managerHome
                                              └── Partner ──▶ /partnerDashboard
```
