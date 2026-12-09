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

`demo.ps1` mở một menu trong terminal. Bấm một phím, không cần Enter:

| Phím | Việc |
|---|---|
| **1** | Build và chạy app, tự mở `http://localhost:5270`. App đang chạy thì tắt, build lại rồi chạy lại |
| **2** | Gửi môn IT003 Cấu trúc dữ liệu và giải thuật, 4 tín chỉ, 9.5 điểm thẳng lên API. In GPA hệ 10 và hệ 4 do máy chủ tính trước và sau khi thêm |
| **3** | Khôi phục 5 môn mẫu |
| **4** | Mở trang web |
| **5** | Tắt app |
| **Q** | Tắt app và thoát |

Không cần đăng nhập hay database: dữ liệu lưu trong bộ nhớ của server. Mỗi lần khởi động lại, app trở về 5 môn mẫu với GPA **7.20 · Khá**. Trình duyệt tiếng Việt hiện `7,20`.

Cách chạy khác:

| Việc | Lệnh |
|---|---|
| Chỉ chạy app, không có menu | `.\run.ps1`, dừng bằng **Ctrl + C** |
| Gọi một thao tác của menu rồi thoát | `.\demo.ps1 start`, `.\demo.ps1 add`, `.\demo.ps1 reset`, `.\demo.ps1 open`, `.\demo.ps1 stop` |
| Windows chặn chạy script | `powershell -ExecutionPolicy Bypass -File .\demo.ps1` |
| macOS / Linux | `dotnet run --project src/GpaDemo.Server`, rồi mở `http://localhost:5270` |
| Visual Studio | Mở `GpaDemo.sln`, nhấn **F5**, dừng bằng **Shift + F5** |

## Các bước demo

Kịch bản đầy đủ có lời thoại và số liệu đối chiếu: [`docs/KICH-BAN-DEMO.md`](docs/KICH-BAN-DEMO.md). Chỉ bước 4 phải gõ tay.

**1. Chạy app:** `.\demo.ps1`, bấm **1**. Thẻ GPA hiện **7.20 · Khá**.

**2. Dùng app trên web:** nhập môn `SE347`, tên `Công nghệ Web và ứng dụng`, 4 tín chỉ, điểm `9.5`, xem GPA dự kiến `7.58`, bấm **Lưu vào bảng điểm**. Thử nhập mã `se3` hoặc điểm `12` để thấy báo lỗi.

**3. Ghi lại kết quả trước khi sửa:** trên web bấm **Khôi phục dữ liệu mẫu**, ở terminal bấm **2**, rồi nhấn **F5** trên web:

```
  Server GPA before : 7.20 / 10   2.80 / 4   Khá
  Added course      : IT003 Cấu trúc dữ liệu và giải thuật, 4 credits, score 9.5
  Server GPA after  : 7.58 / 10   3.00 / 4   Khá
```

Web hiện thêm IT003, GPA **7,58** và **3,00**, khớp với máy chủ.

**4. Đổi quy định:** trong `src/GpaDemo.Shared/AcademicRules.cs` đổi `true` thành `false`:

```csharp
public const bool COUNT_FAILED_COURSES_IN_GPA = false;
```

**5. Chạy lại:** ở terminal bấm **1**, rồi nhấn **F5** trên web. GPA thành **8,00 · Giỏi**, hệ 4 là **3,50**, môn IT004 có nhãn "Không tính GPA".

**6. Chứng minh máy chủ cũng đổi:** bấm **2**, rồi **F5** trên web:

```
  Server GPA before : 8.00 / 10   3.50 / 4   Giỏi
  Added course      : IT003 Cấu trúc dữ liệu và giải thuật, 4 credits, score 9.5
  Server GPA after  : 8.30 / 10   3.60 / 4   Giỏi
```

Web hiện GPA **8,30** và **3,60**, khớp với máy chủ.

**7. Sau demo:** trả dòng ở bước 4 về `true`, bấm **1** để chạy lại hoặc **Q** để thoát.

## Cấu trúc

```
demo.ps1                 Menu chạy demo: build, chạy, thêm môn qua API, reset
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
