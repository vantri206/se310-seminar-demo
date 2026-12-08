# Seminar demo: Sổ tay GPA (Blazor WebAssembly + ASP.NET Core)

Demo cho seminar "WebAssembly trong .NET", Nhóm 12, môn Công nghệ .NET.
Mục đích: cho thấy Frontend (Blazor WebAssembly) và Backend (ASP.NET Core Web API) dùng chung một project C#, nên sửa một quy định thì cả hai cùng đổi.

## Chạy

Yêu cầu: .NET 8 SDK. Visual Studio 2022 17.8+ (hoặc VS Code / Rider).

```powershell
git clone https://github.com/vantri206/se310-seminar-demo.git
cd se310-seminar-demo
dotnet run --project src/GpaDemo.Server
```

Mở `http://localhost:5270`. Trong Visual Studio: mở `GpaDemo.sln`, chọn `GpaDemo.Server` rồi nhấn F5.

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
