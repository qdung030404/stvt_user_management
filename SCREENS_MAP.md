# Bản Đồ Màn Hình & Route — STVT App

File route đầy đủ: [flutter/lib/routes/app_route.dart](../flutter/lib/routes/app_route.dart)

---

## Client (Khách Hàng)

| Route | Screen File | Mô tả | Tham số extra |
|-------|-------------|-------|---------------|
| `/` | `screens/widget_tree.dart` | Kiểm tra token, điều hướng đến home phù hợp | — |
| `/login` | `client/auth/login_screen.dart` | Đăng nhập bằng email | — |
| `/otp` | `client/auth/otp_vertification_screen.dart` | Xác thực OTP | `String` email |
| `/userHome` | `client/home/user_home_screen.dart` | Trang chủ khách hàng | — |
| `/loading` | `client/loading_screen.dart` | Màn chờ có callback | `{message, onComplete}` |
| `/serviceSelection` | `client/service_selection_screen.dart` | Chọn dịch vụ | — |
| `/userInfo` | `client/user_info_screen.dart` | Thông tin người dùng | — |
| `/profileDashboard` | `client/profile_dashboard_screen.dart` | Dashboard hồ sơ | — |
| `/editProfile` | `client/profile/edit_profile_screen.dart` | Chỉnh sửa hồ sơ | — |
| `/editMember` | `client/profile/edit_member_screen.dart` | Chỉnh sửa thành viên | — |
| `/purchaseHistory` | `client/profile/purchase_history_screen.dart` | Lịch sử mua hàng | — |
| `/invoiceDetail` | `client/profile/invoice_detail_screen.dart` | Chi tiết hóa đơn | — |
| `/memberManagement` | `client/member/member_management_screen.dart` | Quản lý thành viên gia đình | — |
| `/orderList` | `client/order_list_screen.dart` | Danh sách đơn hàng | — |
| `/orderDetail` | `partner/partner_order_detail_screen.dart` | Chi tiết đơn hàng | `OrderItem` |
| `/inviteFriends` | `client/invite_friends_screen.dart` | Mời bạn bè | — |
| `/chat` | `client/chat_screen.dart` | Chat | — |
| `/bookingConfirm` | `client/booking_confirmation_screen.dart` | Xác nhận đặt lịch | `{serviceId, serviceTitle, servicePrice}` |
| `/bookingSuccess` | `client/booking_success_screen.dart` | Đặt lịch thành công | — |
| `/bookingHistory` | `client/booking/booking_history_screen.dart` | Lịch sử đặt lịch | — |

---

## Biometrics (Phân Tích Vân Tay)

### 4 Ngón (Cơ bản)

| Route | Screen File | Mô tả | Tham số extra |
|-------|-------------|-------|---------------|
| `/fingerSelection` | `client/finger_selection_screen.dart` | Chọn ngón quét | — |
| `/scan` | `client/scan_screen.dart` | Màn quét đơn | — |
| `/thumbScan` | `client/thumb_scan_screen.dart` | Quét ngón cái | — |
| `/thumbCrop` | `client/thumb_crop_screen.dart` | Crop ảnh ngón cái | `{imagePath: String}` |
| `/multiScan` | `client/multi_scan_screen.dart` | Quét nhiều ngón | `{isLeftHand: bool}` |
| `/fingerScanner` | `client/biometrics/finger_scanner_screen.dart` | Quét vân tay chính | — |
| `/aiAnalysis` | `client/biometrics/ai_analysis_screen.dart` | Phân tích AI | — |
| `/preliminaryResult` | `client/biometrics/preliminary_result_screen.dart` | Kết quả sơ bộ | — |
| `/detailReportBiometrics` | `client/biometrics/detail_report__biometrics_screen.dart` | Báo cáo chi tiết | — |
| `/finalReportBiometrics` | `client/biometrics/final_report_biometrics_screen.dart` | Báo cáo cuối cùng | — |
| `/result` | `client/biometrics/result_screen.dart` | Kết quả tổng | — |
| `/keyRepository` | `client/biometrics/key_repository_screen.dart` | Kho key/báo cáo đã mua | — |
| `/fingerReport` | `client/finger_report_screen.dart` | Báo cáo theo ngón | `{reportId, result}` |

### 10 Ngón (Nâng cao)

| Route | Screen File | Mô tả | Tham số extra |
|-------|-------------|-------|---------------|
| `/tenFingersScanner` | `client/ten_finger_biometrics/ten_fingers_scanner_screen.dart` | Quét 10 ngón | — |
| `/paymentScanner` | `client/ten_finger_biometrics/payment_scanner_screen.dart` | Thanh toán để quét | — |
| `/singleScanner` | `client/ten_finger_biometrics/single_scanner_screen.dart` | Quét từng ngón | — |
| `/summaryReport` | `client/ten_finger_biometrics/sumary_report_screen.dart` | Báo cáo tổng 10 ngón | — |
| `/symmetryComparision` | `client/ten_finger_biometrics/symmetry_comparison_screen.dart` | So sánh đối xứng tay | — |

---

## Booking (Đặt Lịch Chuyên Gia)

| Route | Screen File | Mô tả | Tham số extra |
|-------|-------------|-------|---------------|
| `/expertBooking` | `client/booking/expert_booking_screen.dart` | Danh sách & chọn chuyên gia | — |
| `/paymentBooking` | `client/booking/payment_booking_screen.dart` | Thanh toán đặt lịch | — |
| `/paymentSuccess` | `client/booking/payment_success_screen.dart` | Đặt lịch/thanh toán thành công | — |

---

## Courses (Khóa Học)

| Route | Screen File | Mô tả | Tham số extra |
|-------|-------------|-------|---------------|
| `/courseStore` | `client/courses/workshop_courses_screen.dart` | Danh sách khóa học | — |
| `/courseDetail` | `client/courses/course_detail_screen.dart` | Chi tiết khóa học | `String` courseId |
| `/registCourse` | `client/courses/regist_course_screen.dart` | Đăng ký khóa học | `String?` courseId |
| `/myCourse` | `client/courses/my_course_screen.dart` | Khóa học của tôi | — |
| `/myCourseDetail` | `client/courses/my_course_detail_screen.dart` | Chi tiết khóa học đã mua | — |
| `/lessionDetail` | `client/courses/lesson_detail_screen.dart` | Xem bài học | `{chapterIndex, lessonIndex, isManager}` |
| `/quiz` | `client/courses/quiz_screen.dart` | Làm bài quiz | `String?` quizId |
| `/quizResult` | `client/courses/quiz_result_screen.dart` | Kết quả quiz | `{score, total, time, passingScore}` |

---

## Manager / Admin

### Home & Dashboard

| Route | Screen File | Mô tả |
|-------|-------------|-------|
| `/managerHome` | `manager/home/manager_home_screen.dart` | Trang chủ quản lý |
| `/manageDashboard` | `manager/manager_dashboard.dart` | Dashboard tổng hợp |
| `/analyticsDashboard` | `manager/dashboard/analysis_dashboard_screen.dart` | Phân tích dữ liệu |
| `/leadsDashboard` | `manager/dashboard/leads_dashboard_screen.dart` | Dashboard leads |
| `/leadsAnalytics` | `manager/home/leads_analytics_screen.dart` | Phân tích leads |
| `/income` | `manager/income_screen.dart` | Màn hình doanh thu |

### CRM & Leads

| Route | Screen File | Mô tả | Tham số extra |
|-------|-------------|-------|---------------|
| `/crmLead` | `manager/home/crm_lead_screen.dart` | Danh sách leads (Kanban) | — |
| `/crmLeadDetail` | `manager/home/crm_lead_detail.dart` | Chi tiết lead | `dynamic` lead |
| `/leadLifecycle` | `manager/home/lead_lifecycle_screen.dart` | Vòng đời lead | `LeadCard?` |
| `/leadAssigned` | `manager/lead_assigned_screen.dart` | Lead được giao | `Lead` |
| `/myLeads` | `manager/notification/my_leads_screen.dart` | Leads của tôi | — |
| `/partnersNearbyMap` | `manager/home/partners_nearby_map_screen.dart` | Bản đồ đối tác | `Map?` focusLead |

### Quản Lý Đơn Hàng

| Route | Screen File | Mô tả | Tham số extra |
|-------|-------------|-------|---------------|
| `/orderManagement` | `manager/order/order_management_screen.dart` | Quản lý đơn hàng | `{userId, name, email, phone}` |
| `/createOrder` | `manager/create_order_screen.dart` | Tạo đơn hàng | `{service, isAdmin, customerName, customerId}` |
| `/pendingOrder` | `manager/order/pending_order_screen.dart` | Đơn hàng chờ duyệt | — |
| `/paymentRequest` | `manager/order/payment_request_screen.dart` | Yêu cầu thanh toán | — |
| `/billsList` | `manager/order/bills_list_screen.dart` | Danh sách hóa đơn | — |

### Quản Lý Khóa Học

| Route | Screen File | Mô tả | Tham số extra |
|-------|-------------|-------|---------------|
| `/courseDashboard` | `manager/courses/course_dashboard_screen.dart` | Dashboard khóa học | — |
| `/courseBuilder` | `manager/courses/course_builder_screen.dart` | Tạo/sửa khóa học | `String?` courseId |
| `/courseStats` | `manager/courses/course_stats_screen.dart` | Thống kê khóa học | `String` courseId |
| `/quizBuilder` | `manager/courses/quiz_builder_screen.dart` | Tạo quiz | — |

### Quản Lý Người Dùng & Đối Tác

| Route | Screen File | Mô tả | Tham số extra |
|-------|-------------|-------|---------------|
| `/userDetail` | `manager/users/user_detail_screen.dart` | Chi tiết người dùng | `{userId, name, email, phone, status, statusColor}` |
| `/partnerTree` | `manager/users/partner_tree_screen.dart` | Cây mạng lưới đối tác | `{userId, name, email, phone, code, commission}` |
| `/partnerNetworkDetail` | `manager/users/partner_network_detail_screen.dart` | Chi tiết mạng lưới | `{userId, name, email, phone}` |
| `/transcationHistory` | `manager/users/transaction_history_screen.dart` | Lịch sử giao dịch | — |
| `/upgradePackage` | `manager/users/upgrade_package_screen.dart` | Nâng cấp gói | — |
| `/addPartner` | `manager/add_partner_screen.dart` | Thêm đối tác | `{type, isAdmin}` |

### Hồ Sơ & Hệ Thống

| Route | Screen File | Mô tả |
|-------|-------------|-------|
| `/systemManagement` | `manager/system_management_screen.dart` | Quản lý hệ thống |
| `/packageInventory` | `manager/profile/manage_package_inventory_screen.dart` | Kho gói/license |
| `/requestLocationChange` | `manager/profile/request_location_change_screen.dart` | Yêu cầu đổi vị trí |
| `/partnerKeysManagement` | `manager/partner_keys_management_screen.dart` | Quản lý key đối tác |
| `/partnerRenewal` | `manager/partner_renewal_screen.dart` | Gia hạn gói đối tác |
| `/notification` | `manager/notification/notification_screen.dart` | Thông báo |
| `/withdrawal` | `manager/dashboard/withdrawal_request_screen.dart` | Yêu cầu rút tiền |
| `/withdrawalDetail` | `manager/dashboard/withdrawal_detail_screen.dart` | Chi tiết rút tiền |

---

## Lưu Ý Về Truyền Tham Số

Dữ liệu truyền giữa màn hình dùng `state.extra` của go_router:

```dart
// Truyền dữ liệu
context.push(AppRoutes.orderManagement, extra: {
  'userId': '123',
  'name': 'Nguyễn Văn A',
});

// Nhận dữ liệu trong route builder
final extra = state.extra as Map<String, dynamic>?;
final userId = extra?['userId'] as String?;
```

Khi truyền object phức tạp (Lead, OrderItem, WithdrawalRequest), ép kiểu trực tiếp:
```dart
final lead = state.extra as Lead;
```
