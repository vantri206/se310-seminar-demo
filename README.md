# Seminar demo: Sổ tay GPA (Blazor WebAssembly + ASP.NET Core)

Demo cho seminar "WebAssembly trong .NET", Nhóm 12, môn Công nghệ .NET.
Mục đích: cho thấy Frontend (Blazor WebAssembly) và Backend (ASP.NET Core Web API) dùng chung một project C#, nên sửa một quy định thì cả hai cùng đổi.

## Yêu cầu

- [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0) (kiểm tra: `dotnet --version` ra `8.x`).
- IDE bất kỳ: Visual Studio, VS Code, Rider, Antigravity…
- Cổng `5270` còn trống.

## Cài đặt và chạy

```powershell
git clone https://github.com/vantri206/se310-seminar-demo.git
cd se310-seminar-demo
.\demo.ps1
```

`demo.ps1` mở một menu trong terminal. Mỗi thao tác chỉ cần bấm một phím, không cần Enter:

| Phím | Việc |
|---|---|
| **1** | Build và chạy app, tự mở `http://localhost:5270`. Nếu app đang chạy thì tắt, build lại rồi chạy lại |
| **2** | Kiểm tra máy chủ: in GPA do máy chủ tính, rồi gửi thẳng một môn 5 tín chỉ lên API (không qua web) và in máy chủ nhận hay từ chối |
| **3** | Khôi phục 5 môn mẫu |
| **4** | Mở trang web |
| **5** | Tắt app |
| **Q** | Thoát menu, đồng thời tắt app |

Không cần đăng nhập hay database: dữ liệu lưu trong bộ nhớ của server. Mỗi lần khởi động lại, app trở về 5 môn mẫu: GPA **7.20 · Khá** (trình duyệt tiếng Việt hiện `7,20`).

Cách chạy khác:

| Việc | Lệnh |
|---|---|
| Chỉ chạy app, không có menu | `.\run.ps1` (dừng: **Ctrl + C**) |
| Gọi một thao tác của menu rồi thoát | `.\demo.ps1 start`, `.\demo.ps1 check`, `.\demo.ps1 reset`, `.\demo.ps1 open`, `.\demo.ps1 stop` |
| Windows chặn chạy script | `powershell -ExecutionPolicy Bypass -File .\demo.ps1` |
| macOS / Linux | `dotnet run --project src/GpaDemo.Server`, rồi mở `http://localhost:5270` |
| Visual Studio | Mở `GpaDemo.sln`, nhấn **F5** (dừng: **Shift + F5**) |

## Các bước demo

Kịch bản đầy đủ, lời thoại và số liệu đối chiếu: [`docs/KICH-BAN-DEMO.md`](docs/KICH-BAN-DEMO.md). Chỉ có bước 4 phải gõ tay.

**1. Chạy app:** `.\demo.ps1`, bấm **1**. Kiểm tra thẻ GPA hiện **7.20 · Khá**.

**2. Dùng app trên web:** nhập môn `SE347`, tên `Công nghệ Web và ứng dụng`, 4 tín chỉ, điểm `9.5` → xem trước GPA `7.58`, bấm **Lưu vào bảng điểm**. Thử nhập sai (mã `se3`, điểm `12`) để thấy báo lỗi.

**3. Ghi lại trạng thái trước khi sửa:** trên web bấm **Khôi phục dữ liệu mẫu**, rồi ở terminal bấm **2**:

```
  GPA computed by server : 7.2 / 10, 2.8 / 4, Khá
  Server response        : ACCEPTED (HTTP 200)
```

**4. Đổi quy định:** sửa 2 dòng trong `src/GpaDemo.Shared`:

```csharp
// Course.cs
[Range(1, 6, ErrorMessage = "Số tín chỉ phải từ 1 đến 6")]   // đổi thành:
[Range(1, 4, ErrorMessage = "Mỗi môn tối đa 4 tín chỉ")]

// AcademicRules.cs
public const bool COUNT_FAILED_COURSES_IN_GPA = true;          // đổi thành:
public const bool COUNT_FAILED_COURSES_IN_GPA = false;
```

**5. Chạy lại:** ở terminal bấm **1**, rồi nhấn **F5** trên trình duyệt.

**6. Chứng minh cả hai bên cùng đổi:**
- Web: GPA thành **8.00 · Giỏi**, môn IT004 có nhãn "Không tính GPA", gõ 5 tín chỉ thì form báo ngay "Mỗi môn tối đa 4 tín chỉ".
- Terminal: bấm **2**, kết quả mới nằm ngay dưới kết quả ở bước 3:

```
  GPA computed by server : 8 / 10, 3.5 / 4, Giỏi
  Server response        : REJECTED (HTTP 400)
                           Credits: Mỗi môn tối đa 4 tín chỉ
```

**7. Sau demo:** trả 2 dòng ở bước 4 về như cũ, bấm **1** để chạy lại hoặc **Q** để thoát.

## Cấu trúc

```
demo.ps1                 Menu chạy demo (build, chạy, kiểm tra máy chủ, reset)
run.ps1                  Chỉ build và chạy app
GpaDemo.sln
├── src/GpaDemo.Shared   Class Library dùng chung
│   ├── Course.cs            Model + quy định nhập liệu (Data Annotations)
│   ├── AcademicRules.cs     Điểm đạt, cờ tính môn chưa đạt, danh sách học kỳ
│   └── GpaCalculator.cs     Công thức GPA, quy đổi hệ 4, xếp loại
├── src/GpaDemo.Server   ASP.NET Core Web API, đồng thời phục vụ các tệp Blazor
│   ├── Controllers/CoursesController.cs
│   ├── Services/CourseStore.cs      Lưu trong bộ nhớ (không cần database)
│   └── GpaDemo.Server.http          Các request mẫu (Visual Studio / Rider / REST Client)
└── src/GpaDemo.Client   Blazor WebAssembly (giao diện)
    ├── Pages/Home.razor
    ├── Components/                  StatCard, GpaRing, ToastHost, Icon…
    ├── Services/CourseApiClient.cs
    └── wwwroot/css/app.css
```

## Tài liệu kèm theo

- `docs/KICH-BAN-DEMO.md`: kịch bản đọc theo khoảng 7 phút, lời thoại, số liệu đối chiếu, câu hỏi có thể gặp.
- `docs/hinh-minh-hoa/*.png`: hình cho slide (3840×2160):
  - `01-co-che-3-buoc.png`: slide 12, cơ chế hoạt động.
  - `02-kien-truc-demo.png`: trước demo, cấu trúc solution.
  - `03-mot-quy-dinh-hai-cach.png`: sau demo, so sánh với React.
- Sửa hình: chỉnh `docs/hinh-minh-hoa/src/*.html`, rồi chạy `docs/hinh-minh-hoa/render.ps1` (cần Edge hoặc Chrome).
