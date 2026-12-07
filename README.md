# Expense Tracker

Ứng dụng Flutter quản lý thu chi cá nhân. Bạn có thể ghi giao dịch thu, chi và vay/nợ, phân loại theo danh mục, theo dõi hũ chi tiêu, chọn đơn vị tiền tệ chính và lọc lịch sử giao dịch.

## Ảnh giao diện

| Chào mừng | Giới thiệu tính năng | Danh mục chi tiêu |
| --- | --- | --- |
| <img src="docs/screenshots/welcome.png" width="220" alt="Màn hình chào mừng"> | <img src="docs/screenshots/features.png" width="220" alt="Giới thiệu tính năng"> | <img src="docs/screenshots/categories.png" width="220" alt="Danh mục chi tiêu"> |

| Tiền tệ chính | Danh sách tiền tệ |
| --- | --- |
| <img src="docs/screenshots/primary-currency.png" width="220" alt="Chọn tiền tệ chính"> | <img src="docs/screenshots/currency-list.png" width="220" alt="Danh sách tiền tệ và ảnh cờ"> |

| Thêm giao dịch | Bộ lọc giao dịch | Lịch sử giao dịch |
| --- | --- | --- |
| <img src="docs/screenshots/add-transaction.png" width="220" alt="Thêm giao dịch"> | <img src="docs/screenshots/transaction-filters.png" width="220" alt="Lọc giao dịch theo thời gian, danh mục và số tiền"> | <img src="docs/screenshots/transaction-history.png" width="220" alt="Lịch sử giao dịch sau khi lọc"> |

## Cài đặt từ Git

### 1. Chuẩn bị môi trường Android

- Git và Flutter SDK có Dart tương thích với ràng buộc `^3.12.2` trong [pubspec.yaml](pubspec.yaml).
- Android Studio, Android SDK và JDK 17. Dùng Android Emulator hoặc điện thoại Android đã bật USB debugging.
- Để triển khai Firebase riêng, cài thêm Firebase CLI, Node.js và npm. [Hướng dẫn cài Firebase CLI](https://firebase.google.com/docs/cli)

### 2. Clone và cài thư viện

```bash
git clone https://github.com/thuhangvtt/expense-tracker.git
cd expense-tracker
flutter doctor
flutter pub get
```

Nếu `flutter doctor` báo chưa chấp nhận giấy phép Android, chạy `flutter doctor --android-licenses`.

### 3. Chọn dự án Firebase

Repo đã có cấu hình client trỏ đến `expensetracker-cbd89`. Nếu bạn được phép dùng backend này, chuyển đến bước 4. Để triển khai bản độc lập, tạo dự án Firebase của bạn, bật **Authentication → Email/Password**, tạo cơ sở dữ liệu **Cloud Firestore** mặc định và khởi tạo **Cloud Storage**.

Từ thư mục gốc của repo, chạy các lệnh sau và thay `YOUR_PROJECT_ID` bằng ID dự án Firebase của bạn. Với cấu hình Android hiện tại, mã ứng dụng là `com.example.expense_tracker`. [Hướng dẫn FlutterFire](https://firebase.google.com/docs/flutter/setup)

```bash
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --project=YOUR_PROJECT_ID --platforms=android
firebase deploy --only firestore:rules,firestore:indexes --project YOUR_PROJECT_ID
```

Kiểm tra `lib/firebase_options.dart` và `android/app/google-services.json` cùng trỏ đến dự án mới. Nếu thiếu file JSON, tải file từ **Project settings → Your apps** và đặt vào `android/app/`.

Trong **Storage → Rules**, thêm các khối sau bên trong `match /b/{bucket}/o` rồi bấm **Publish**. Ảnh cờ được đọc công khai. Quyền truy cập ảnh đại diện qua SDK được giới hạn theo UID của chủ tài khoản.

```firebase
match /currency_flags/{fileName} {
  allow get: if true;
}

match /profile_pictures/{fileName} {
  allow get, create, update: if request.auth != null
    && fileName == request.auth.uid + '.jpg';
}
```

Nạp danh sách tiền tệ và ảnh cờ cho backend mới bằng [seed_firebase.js](seed_firebase.js).

1. Đổi giá trị `storageBucket` trong script thành tên bucket của dự án mới, bỏ tiền tố `gs://`.
2. Đặt khóa service account **của cùng dự án mới** trong `serviceAccount.json` ở thư mục gốc. Giữ file này ở máy và không commit lên Git.
3. Chạy các lệnh dưới đây. Kiểm tra Firestore có tài liệu `currencies/VND` và Storage có `currency_flags/vn.png`. Script ghi đè tài liệu tiền tệ và ảnh cờ trùng tên khi chạy lại.

   ```bash
   npm ci
   node seed_firebase.js
   ```

### 4. Chạy ứng dụng

Mở emulator hoặc kết nối điện thoại rồi chạy:

```bash
flutter devices
flutter run
```

Nếu có nhiều thiết bị, dùng `flutter run -d DEVICE_ID` với ID từ `flutter devices`. Đăng ký tài khoản thử nghiệm, chọn VND và tạo một giao dịch để kiểm tra kết nối Firebase.

## Đóng gói và triển khai Android

Trước khi build bản release, thêm dòng dưới đây vào trong thẻ `<manifest>`, bên ngoài `<application>`, tại `android/app/src/main/AndroidManifest.xml`. Cấu hình hiện tại chỉ khai báo quyền Internet cho bản debug và profile.

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Để cài thử bản APK trên thiết bị, chạy:

```bash
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Để phát hành qua Google Play, đặt `applicationId` riêng, đăng ký mã ứng dụng tương ứng trên Firebase và cấu hình khóa ký phát hành trong `android/app/build.gradle.kts`. Repo hiện dùng khóa debug cho bản release. Sau khi cấu hình, build AAB và tải `build/app/outputs/bundle/release/app-release.aab` lên Play Console. [Hướng dẫn phát hành Android của Flutter](https://docs.flutter.dev/deployment/android)

```bash
flutter build appbundle --release
```
