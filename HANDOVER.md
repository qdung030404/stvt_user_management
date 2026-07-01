# Tài Liệu Bàn Giao Dự Án STVT App
> Sinh Trắc Vân Tay — Ứng dụng phân tích dấu vân tay & hệ sinh thái kinh doanh đa tầng

---

## Mục Lục

1. [Tổng Quan Dự Án](#1-tổng-quan-dự-án)
2. [Kiến Trúc Hệ Thống](#2-kiến-trúc-hệ-thống)
3. [Cài Đặt Môi Trường](#3-cài-đặt-môi-trường)
4. [Cấu Trúc Thư Mục](#4-cấu-trúc-thư-mục)
5. [Luồng Người Dùng](#5-luồng-người-dùng)
6. [Phân Quyền Theo Vai Trò](#6-phân-quyền-theo-vai-trò)
7. [API & Tích Hợp](#7-api--tích-hợp)
8. [AI Engine (Python)](#8-ai-engine-python)
9. [Build & Deploy](#9-build--deploy)
10. [Các Màn Hình & Route](#10-các-màn-hình--route)
11. [Những Điều Cần Lưu Ý](#11-những-điều-cần-lưu-ý)
12. [Liên Hệ & Tài Nguyên](#12-liên-hệ--tài-nguyên)

---

## 1. Tổng Quan Dự Án

**STVT App** là ứng dụng di động Flutter được xây dựng xoay quanh công nghệ phân tích sinh trắc vân tay (fingerprint biometrics) kết hợp AI. Dự án gồm **4 trụ cột** chính:

| Trụ cột | Mô tả |
|---------|-------|
| **Biometrics** | Quét & phân tích 4–10 dấu vân tay, tạo báo cáo trí thông minh |
| **Expert Network** | Đặt lịch tư vấn với chuyên gia, tích hợp thanh toán |
| **Academy** | Hệ thống khóa học trực tuyến, quiz, cấp chứng chỉ |
| **Partnership** | Hệ thống đại lý đa cấp, quản lý key/license, CRM |

**Version hiện tại:** v0.1.9+9  
**Thị trường mục tiêu:** Việt Nam (mở rộng quốc tế)

---

## 2. Kiến Trúc Hệ Thống

```
┌─────────────────────────────────────────────────┐
│              Flutter Mobile App                  │
│   (Client / Manager / Partner roles)             │
└──────────────┬──────────────────┬────────────────┘
               │                  │
               ▼                  ▼
┌──────────────────┐   ┌─────────────────────────┐
│  AI Engine       │   │  Backend API Server      │
│  Python/FastAPI  │   │  (crm.mentoredu.vn)      │
│  api.stvt.ai...  │   │  Auth, CRM, Orders,      │
│  YOLOv8 + OpenCV │   │  Courses, Payments       │
└──────────────────┘   └─────────────────────────┘
```

**Công nghệ sử dụng:**

| Tầng | Công nghệ |
|------|-----------|
| Mobile | Flutter (Dart), go_router, Provider |
| AI/ML | Python FastAPI, YOLOv8, OpenCV, NumPy |
| AI APIs | OpenAI, Azure OpenAI, Google Gemini |
| Maps | Track-Asia (bản đồ Việt Nam) |
| Backend | REST API tại crm.mentoredu.vn |

---

## 3. Cài Đặt Môi Trường

### 3.1 Flutter App

**Yêu cầu:**
- Flutter SDK >= 3.x
- Dart SDK >= 3.x
- Android Studio / VS Code
- Android SDK (API 21+) hoặc Xcode (iOS 12+)

**Các bước cài đặt:**
```bash
# 1. Di chuyển vào thư mục flutter
cd flutter

# 2. Cài dependencies
flutter pub get

# 3. Chạy trên thiết bị/emulator
flutter run

# 4. Chạy web (nếu cần)
flutter run -d chrome
```

**Cấu hình môi trường** — sửa file [flutter/lib/constants/defined.dart](flutter/lib/constants/defined.dart):
```dart
// Chế độ DEV: dùng server nội bộ
static const String MODE_RUN = "DEV";
static const String IP_SERVER = "172.27.37.89"; // IP máy chủ nội bộ

// Chế độ REAL: dùng server production
static const String MODE_RUN = "REAL";
```

> **Quan trọng:** `DEBUG_UNLOCK_ALL = true` hiện đang bật — tắt đi khi build production.

### 3.2 AI Engine (Python)

**Yêu cầu:**
- Python 3.9+
- pip

**Các bước cài đặt:**
```bash
# 1. Di chuyển vào thư mục ai_engine
cd ai_engine

# 2. Tạo virtual environment
python -m venv venv
venv\Scripts\activate  # Windows

# 3. Cài dependencies
pip install -r requirements.txt

# 4. Tạo file .env (copy từ .env.local)
# Điền các API key: OpenAI, Azure, Gemini

# 5. Chạy server
cd src
uvicorn main:app --host 0.0.0.0 --port 8003 --reload
```

**Biến môi trường cần thiết** (file `ai_engine/src/.env.local`):
```env
OPENAI_API_KEY=...
AZURE_OPENAI_KEY=...
AZURE_OPENAI_ENDPOINT=...
GOOGLE_GEMINI_API_KEY=...
```

---

## 4. Cấu Trúc Thư Mục

```
stvt-app/
├── flutter/                    # Ứng dụng di động Flutter
│   ├── lib/
│   │   ├── main.dart           # Entry point
│   │   ├── constants/          # Cấu hình, màu sắc
│   │   ├── routes/             # Định nghĩa tất cả route
│   │   ├── models/             # Data models
│   │   ├── services/           # API calls, auth
│   │   ├── components/         # Widget dùng chung
│   │   ├── screens/
│   │   │   ├── client/         # Màn hình dành cho khách hàng
│   │   │   ├── manager/        # Màn hình dành cho quản lý/admin
│   │   │   └── partner/        # Màn hình dành cho đối tác
│   │   └── theme/              # Theme toàn app
│   └── pubspec.yaml
│
├── ai_engine/                  # Backend AI phân tích vân tay
│   ├── src/
│   │   ├── main.py             # FastAPI app
│   │   ├── mylib/              # Thuật toán xử lý vân tay
│   │   └── .env.local          # API keys (KHÔNG commit lên git)
│   ├── models/                 # Model YOLOv8 (yolov8n-cls.pt)
│   └── requirements.txt
│
├── docs/                       # Tài liệu dự án
│   ├── HANDOVER.md             # File này
│   ├── ARCHITECTURE.md         # Kiến trúc chi tiết
│   ├── SETUP.md                # Hướng dẫn setup
│   └── SCREENS_MAP.md          # Bản đồ màn hình
│
└── mobile-app/                 # App React Native (phụ, ít dùng)
```

---

## 5. Luồng Người Dùng

### Luồng Khách Hàng (Client)
```
Mở app → WidgetTree (kiểm tra token)
    → Chưa đăng nhập → LoginScreen → OTP → UserHomeScreen
    → Đã đăng nhập   → UserHomeScreen
        ├── Quét vân tay → FingerSelection → Scanner → AI Analysis
        │                → PreliminaryResult → DetailReport → FinalReport
        ├── Đặt lịch chuyên gia → ExpertBooking → PaymentBooking → Success
        ├── Khóa học → WorkshopCourses → CourseDetail → Lessons → Quiz
        └── Hồ sơ → EditProfile / PurchaseHistory / MemberManagement
```

### Luồng Manager/Admin
```
Đăng nhập → ManagerHomeScreen
    ├── Dashboard (doanh thu, leads, phân tích)
    ├── CRM Leads → LeadDetail → LeadLifecycle
    ├── Quản lý đơn hàng → OrderManagement → OrderDetail
    ├── Quản lý khóa học → CourseDashboard → CourseBuilder
    ├── Mạng lưới đối tác → PartnerTree → UserDetail
    └── Rút tiền / Thanh toán → WithdrawalHistory
```

### Luồng Partner
```
Đăng nhập → PartnerDashboard
    ├── Xem danh sách khách hàng
    ├── Chi tiết đơn hàng
    └── Yêu cầu đổi vị trí làm việc
```

---

## 6. Phân Quyền Theo Vai Trò

Phân quyền được xử lý tại `WidgetTree` dựa theo dữ liệu user trả về từ API:

| Role | Home Screen | Tính năng đặc biệt |
|------|-------------|-------------------|
| **Client** | UserHomeScreen | Quét vân tay, đặt lịch, khóa học |
| **Manager/Admin** | ManagerHomeScreen | CRM, dashboard, quản lý toàn bộ |
| **Partner** | PartnerDashboard | Xem khách hàng, đơn hàng của mình |

Token được lưu tại SharedPreferences với key: `xto_access_token`  
Header gửi lên API: `X-Xto-Access-Token: <token>`

---

## 7. API & Tích Hợp

### 7.1 API Server Chính (CRM Backend)
- **Production:** `https://crm.mentoredu.vn`
- **Dev:** `http://172.27.37.89`
- **File xử lý:** [flutter/lib/services/api_service.dart](flutter/lib/services/api_service.dart)

Tất cả request đều qua:
- `POST /API/...` — tạo/cập nhật dữ liệu
- `GET /API/...` — lấy dữ liệu

### 7.2 AI Server (Phân tích vân tay)
- **Production:** `https://api.stvt.ai4experts.com`
- **Dev:** `http://172.27.37.89:8003`
- **Endpoint chính:** `POST /analyze` — nhận ảnh vân tay, trả kết quả phân loại

### 7.3 Bản Đồ (Track-Asia)
- Key: `cff30c1057b5d17784676545f6d44ddbef`
- Style URL: `https://maps.track-asia.com/styles/v2/streets.json`
- Geocode / Autocomplete / Place Details đều dùng API Track-Asia

### 7.4 Thanh Toán
Tích hợp qua backend API — các phương thức: MoMo, ZaloPay, chuyển khoản ngân hàng, thẻ quốc tế.

---

## 8. AI Engine (Python)

**Quy trình phân tích một dấu vân tay:**

```
Ảnh đầu vào
    → Tăng cường ảnh (fingerprint_enhance.py)
    → Phân đoạn ngón tay (segmentation_service.py)
    → Phân loại mẫu (YOLOv8: Whorl / Loop / Arch)
    → Đếm gờ vân tay (ridge_counter.py)
    → Xác định điểm core & delta (find_core_and_delta.py)
    → Tạo bản đồ luồng (ridge_flow_map.py)
    → Sinh báo cáo (OpenAI / Gemini)
    → Trả JSON kết quả
```

**8 loại mẫu vân tay được phân loại:**

| Ký hiệu | Tên tiếng Anh | Ý nghĩa |
|---------|---------------|---------|
| WP | Whorl Plain | Vòng xoắn trơn |
| WS | Whorl Spiral | Vòng xoắn ốc |
| WI | Whorl Imploding | Vòng xoắn thu |
| WE | Whorl Elongated | Vòng xoắn kéo dài |
| UL | Ulnar Loop | Móc trụ |
| AT | Arch Tented | Vòm lều |
| AS | Arch Simple | Vòm đơn |
| RL | Radial Loop | Móc quay |

**Model AI:** `ai_engine/models/yolov8n-cls.pt` — YOLOv8 nano classification

---

## 9. Build & Deploy

### Build Flutter

```bash
cd flutter

# Android APK
flutter build apk --release

# Android App Bundle (Google Play)
flutter build appbundle --release

# Web (deploy lên /m/)
flutter build web --release --base-href /m/

# iOS
flutter build ipa --release
```

### Deploy AI Engine

```bash
cd ai_engine/src
uvicorn main:app --host 0.0.0.0 --port 8003
```

Trên production nên dùng **gunicorn** + **nginx** hoặc chạy với **systemd service**.

### Kiểm tra trước khi build production

- [ ] `MODE_RUN = "REAL"` trong `defined.dart`
- [ ] `DEBUG_UNLOCK_ALL = false` trong `defined.dart`
- [ ] Cập nhật `APP_VERSION` trong `defined.dart`
- [ ] Kiểm tra signing key Android (`android/app/build.gradle`)
- [ ] Kiểm tra provisioning profile iOS

---

## 10. Các Màn Hình & Route

Xem chi tiết tại [docs/SCREENS_MAP.md](docs/SCREENS_MAP.md).

Tóm tắt nhanh — file route: [flutter/lib/routes/app_route.dart](flutter/lib/routes/app_route.dart)

| Route | Screen | Vai trò |
|-------|--------|---------|
| `/` | WidgetTree | Tất cả |
| `/login` | LoginScreen | Tất cả |
| `/userHome` | UserHomeScreen | Client |
| `/managerHome` | ManagerHomeScreen | Manager |
| `/fingerScanner` | FingerScannerScreen | Client |
| `/tenFingersScanner` | TenFingersScannerScreen | Client |
| `/expertBooking` | ExpertBookingScreen | Client |
| `/courseStore` | WorkshopCoursesScreen | Client |
| `/crmLead` | CrmLeadsScreen | Manager |
| `/orderManagement` | OrderManagementScreen | Manager |
| `/partnerTree` | PartnerTreeScreen | Manager |
| `/leadsDashboard` | LeadsDashboardScreen | Manager |

---

## 11. Những Điều Cần Lưu Ý

### Vấn đề đã biết
- **Bản đồ Track-Asia** có thể crash trên một số thiết bị cũ — cần xử lý null safety tại các widget bản đồ.
- `DEBUG_UNLOCK_ALL = true` đang mở khóa tất cả tính năng — **phải tắt** khi release.
- File `.env.local` chứa API key **không được commit** lên git (đã có trong `.gitignore`).

### Quy trình phân tích 10 ngón
1. Quét từng ngón (ThumbScan → MultiScan → SingleScanner)
2. Crop ảnh tại ThumbCropScreen
3. Gửi từng ảnh lên AI Engine `/analyze`
4. Tổng hợp kết quả tại SummaryReportScreen
5. So sánh đối xứng tại SymmetryComparisonScreen

### State Management
- **Provider** dùng cho auth state (`AuthService`)
- **Riverpod** dùng ở một số màn hình mới hơn
- Token lưu `SharedPreferences`, key: `xto_access_token`

### Điều hướng
Toàn bộ điều hướng dùng **go_router**. Dữ liệu truyền giữa màn hình qua `state.extra` — xem comment trong `app_route.dart` để biết kiểu dữ liệu cần truyền.

---

## 12. Liên Hệ & Tài Nguyên

### Server Production
| Dịch vụ | URL |
|---------|-----|
| Backend API | https://crm.mentoredu.vn |
| AI Server | https://api.stvt.ai4experts.com |
| Dev Server | http://172.27.37.89 (AI: :8003) |

### Tài liệu trong thư mục `docs/`
- `project_overview.md` — Tổng quan 4 trụ cột kinh doanh
- `mobile_app_flow.md` — Luồng chi tiết của app
- `fingerprint_types.md` — 8 loại mẫu vân tay
- `intelligence_mapping_logic.md` — Mapping não bộ 10 vùng
- `professional_report_blueprint.md` — Cấu trúc báo cáo
- `ARCHITECTURE.md` — Kiến trúc hệ thống chi tiết (file này)
- `SCREENS_MAP.md` — Bản đồ toàn bộ màn hình

### Công cụ phát triển
- **IDE:** VS Code / Android Studio
- **Test thiết bị:** Android emulator + thiết bị thật
- **API test:** Postman / curl với header `X-Xto-Access-Token`
