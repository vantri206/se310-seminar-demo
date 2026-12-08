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
.\run.ps1
```

`run.ps1` tự build, chạy server rồi mở `http://localhost:5270` trên trình duyệt. Không cần đăng nhập hay database: dữ liệu lưu trong bộ nhớ của server.

| Việc | Lệnh |
|---|---|
| Chạy | `.\run.ps1` |
| Chạy, không tự mở trình duyệt | `.\run.ps1 -NoBrowser` |
| Dừng | **Ctrl + C** trong terminal đang chạy |
| Windows chặn chạy script | `powershell -ExecutionPolicy Bypass -File .\run.ps1` |
| macOS / Linux | `dotnet run --project src/GpaDemo.Server`, rồi mở `http://localhost:5270` |
| Visual Studio | Mở `GpaDemo.sln`, nhấn **F5** (dừng: **Shift + F5**) |

Mỗi lần khởi động lại, app trở về 5 môn mẫu: GPA **7.20 · Khá** (trình duyệt tiếng Việt hiện `7,20`).

## Các bước demo

Kịch bản đầy đủ, lời thoại và số liệu đối chiếu: [`docs/KICH-BAN-DEMO.md`](docs/KICH-BAN-DEMO.md).

**1. Chạy app:** `.\run.ps1`, kiểm tra thẻ GPA hiện **7.20 · Khá**.

**2. Dùng app trên web:** nhập môn `SE347`, tên `Công nghệ Web và ứng dụng`, 4 tín chỉ, điểm `9.5` → xem trước GPA `7.58`, bấm **Lưu vào bảng điểm**. Thử nhập sai (mã `se3`, điểm `12`) để thấy báo lỗi.

**3. Đổi quy định:** sửa 2 dòng trong `src/GpaDemo.Shared`:

```csharp
// Course.cs
[Range(1, 6, ErrorMessage = "Số tín chỉ phải từ 1 đến 6")]   // đổi thành:
[Range(1, 4, ErrorMessage = "Mỗi môn tối đa 4 tín chỉ")]

// AcademicRules.cs
public const bool COUNT_FAILED_COURSES_IN_GPA = true;          // đổi thành:
public const bool COUNT_FAILED_COURSES_IN_GPA = false;
```

**4. Chạy lại:** **Ctrl + C** rồi `.\run.ps1`. GPA đổi thành **8.00 · Giỏi**, môn IT004 có nhãn "Không tính GPA", nhập 5 tín chỉ thì form báo "Mỗi môn tối đa 4 tín chỉ".

**5. "Hack": gửi thẳng request lên API, bỏ qua giao diện.** Mở terminal thứ hai (server vẫn đang chạy):

```powershell
'{"code":"SE999","name":"Hack request","semester":"HK1 2025-2026","credits":5,"score":9.5}' | curl.exe -s -X POST http://localhost:5270/api/courses -H "Content-Type: application/json" --data-binary "@-"
```

Sau khi đổi quy định, máy chủ trả `400` với `"Credits":["Mỗi môn tối đa 4 tín chỉ"]` (trước khi đổi thì trả `200` và thêm môn). Trên macOS/Linux dùng `curl` thay cho `curl.exe`. Với Visual Studio / Rider (hoặc VS Code có extension REST Client) có thể gửi mục 3 trong `src/GpaDemo.Server/GpaDemo.Server.http`.

**6. Sau demo:** trả 2 dòng ở bước 3 về như cũ để lần sau demo lại từ đầu.

Lệnh phụ:

| Việc | Lệnh |
|---|---|
| Khôi phục 5 môn mẫu (không cần khởi động lại) | `curl.exe -X POST http://localhost:5270/api/courses/reset` hoặc bấm **Khôi phục dữ liệu mẫu** trên web |
| Xem GPA do máy chủ tính | `curl.exe http://localhost:5270/api/courses/summary` |

## Cấu trúc

```
GpaDemo.sln
├── src/GpaDemo.Shared   Class Library dùng chung
│   ├── Course.cs            Model + quy định nhập liệu (Data Annotations)
│   ├── AcademicRules.cs     Điểm đạt, cờ tính môn chưa đạt, danh sách học kỳ
│   └── GpaCalculator.cs     Công thức GPA, quy đổi hệ 4, xếp loại
├── src/GpaDemo.Server   ASP.NET Core Web API, đồng thời phục vụ các tệp Blazor
│   ├── Controllers/CoursesController.cs
│   ├── Services/CourseStore.cs      Lưu trong bộ nhớ (không cần database)
│   └── GpaDemo.Server.http          Các request "hack" dùng khi demo
└── src/GpaDemo.Client   Blazor WebAssembly (giao diện)
    ├── Pages/Home.razor
    ├── Components/                  StatCard, GpaRing, ToastHost, Icon…
    ├── Services/CourseApiClient.cs
    └── wwwroot/css/app.css
```

## Tài liệu kèm theo

- `docs/KICH-BAN-DEMO.md`: kịch bản 5 phút, lời thoại, số liệu đối chiếu, câu hỏi có thể gặp.
- `docs/hinh-minh-hoa/*.png`: hình cho slide (3840×2160):
  - `01-co-che-3-buoc.png`: slide 12, cơ chế hoạt động.
  - `02-kien-truc-demo.png`: trước demo, cấu trúc solution.
  - `03-mot-quy-dinh-hai-cach.png`: sau demo, so sánh với React.
- Sửa hình: chỉnh `docs/hinh-minh-hoa/src/*.html`, rồi chạy `docs/hinh-minh-hoa/render.ps1` (cần Edge hoặc Chrome).
