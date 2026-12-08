# Seminar demo: Sổ tay GPA (Blazor WebAssembly + ASP.NET Core)

Demo cho seminar "WebAssembly trong .NET", Nhóm 12, môn Công nghệ .NET.
Mục đích: cho thấy Frontend (Blazor WebAssembly) và Backend (ASP.NET Core Web API) dùng chung một project C#, nên sửa một quy định thì cả hai cùng đổi.

## Chạy

Yêu cầu: .NET 8 SDK. Dùng IDE nào cũng được (Visual Studio, VS Code, Rider…).

```powershell
git clone https://github.com/vantri206/se310-seminar-demo.git
cd se310-seminar-demo
.\run.ps1
```

`run.ps1` build, chạy server và tự mở `http://localhost:5270`. Dừng bằng **Ctrl + C**. Thêm `-NoBrowser` nếu không muốn tự mở trình duyệt.

Nếu Windows chặn chạy script: `powershell -ExecutionPolicy Bypass -File .\run.ps1`. Trên macOS/Linux: `dotnet run --project src/GpaDemo.Server`.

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
