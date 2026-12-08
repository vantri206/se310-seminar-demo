# Kịch bản demo (khoảng 5 phút)

**Thông điệp cần chứng minh:** Slide 6 nêu hai nhược điểm của web truyền thống là "phải duy trì song song" và "khó đồng bộ logic". Demo này cho thấy Blazor WebAssembly giải quyết đúng hai điểm đó: Frontend và Backend dùng chung một project C#, nên **sửa một chỗ thì cả hai cùng đổi**.

Demo thao tác trực tiếp trên app và trên code, **không dùng DevTools**.

---

## 1. Chuẩn bị (trước giờ trình bày)

| Việc | Chi tiết |
|---|---|
| Mở project | Thư mục repo bằng IDE bất kỳ (cần .NET 8 SDK), hoặc `GpaDemo.sln` bằng Visual Studio 2022 17.8+ |
| Project khởi động | `GpaDemo.Server` (đã đặt sẵn là project đầu tiên trong solution) |
| Mở sẵn các tab code | `GpaDemo.Shared/Course.cs`, `GpaDemo.Shared/AcademicRules.cs`, `GpaDemo.Client/Pages/Home.razor`, `GpaDemo.Server/Controllers/CoursesController.cs`, `GpaDemo.Server/GpaDemo.Server.http` |
| Phóng to | Visual Studio: zoom code 150% (Ctrl + lăn chuột). Trình duyệt: Ctrl + `+` đến 125–150% |
| Chạy thử một lượt | Chạy app, bấm **Khôi phục dữ liệu mẫu**, kiểm tra thẻ GPA hiện **7.20 · Khá** |
| Slide | Chèn `hinh-minh-hoa/02-kien-truc-demo.png` trước demo, `hinh-minh-hoa/03-mot-quy-dinh-hai-cach.png` sau demo |
| Dự phòng | Quay sẵn video toàn bộ kịch bản, phòng khi máy chiếu hoặc máy tính gặp sự cố |

**Cách chạy app** (chọn một):

- Terminal của IDE bất kỳ, ở thư mục gốc: `.\run.ps1` (tự build, chạy server và mở `http://localhost:5270`). Dừng bằng **Ctrl + C**.
- Visual Studio: nhấn **F5**. Dừng bằng **Shift + F5**.

> Dữ liệu được lưu trong bộ nhớ của máy chủ (không dùng database). Mỗi lần khởi động lại, app trở về 5 môn mẫu.

---

## 2. Kịch bản chi tiết

### 0:00 – 0:30 · Giới thiệu cấu trúc (slide hình 02)

**Làm:** Chiếu slide "Một project dùng chung, hai nơi sử dụng", sau đó chuyển sang Solution Explorer chỉ vào 3 project.

**Nói:**
> "Ở phần mở đầu, nhóm có nói web truyền thống phải duy trì Frontend và Backend song song nên khó đồng bộ logic. Demo này có 3 project: Client là Blazor WebAssembly chạy trong trình duyệt, Server là Web API, và ở giữa là project Shared. Quy định nhập liệu và công thức tính GPA chỉ nằm ở Shared, cả hai bên cùng dùng."

### 0:30 – 1:30 · Dùng app

**Làm:**
1. Giới thiệu nhanh màn hình: 4 thẻ tổng kết, form thêm môn, bảng điểm.
2. Ở form **Thêm môn học**, nhập điểm `9.5`. Khung **"GPA nếu thêm môn này"** hiện ngay `7.58 ▲ 0.38` và điểm chữ **A**.
3. Nhập sai để xem báo lỗi: mã môn `se3` → *"Mã môn gồm 2–4 chữ in hoa và 3 chữ số…"*; điểm `12` → *"Điểm phải từ 0 đến 10"*.
4. Sửa lại cho đúng: mã `SE347`, tên `Công nghệ Web và ứng dụng`, 4 tín chỉ, điểm `9.5`. Bấm **Lưu vào bảng điểm**.
5. Chỉ ra: dòng mới sáng lên trong bảng, thông báo "Đã lưu SE347 lên máy chủ", thẻ GPA tăng lên **7.58**.
6. (Nếu còn thời gian) bấm chip **HK2 2024-2025** để lọc, cuối bảng hiện "Điểm TB học kỳ".

**Nói:**
> "Toàn bộ giao diện này là mã C# đang chạy trong trình duyệt, không phải trên máy chủ. Khi gõ điểm, GPA xem trước đổi ngay, vì phép tính chạy ngay trên máy em, chưa gửi gì đi. Chỉ khi bấm Lưu mới gọi API."

### 1:30 – 2:10 · Xem code

**Làm:** Mở lần lượt các tab đã chuẩn bị:

| Tệp | Chỉ vào |
|---|---|
| `Shared/Course.cs` | Các thuộc tính `[Required]`, `[RegularExpression]`, `[Range]` |
| `Client/Pages/Home.razor` | `<DataAnnotationsValidator />` trong `EditForm` và dòng `GpaCalculator.Summarize(_courses)` |
| `Server/Controllers/CoursesController.cs` | `[ApiController]` và action `GetSummary()` gọi đúng `GpaCalculator.Summarize` |

**Nói:**
> "Form ở Frontend kiểm tra bằng chính các attribute này. Phía máy chủ, `[ApiController]` cũng tự kiểm tra bằng đúng các attribute đó. Hàm tính GPA cũng chỉ có một bản."

### 2:10 – 3:40 · Tình huống: nhà trường đổi quy định

**Nói:**
> "Giả sử phòng đào tạo ra hai quy định mới: mỗi môn tối đa 4 tín chỉ, và môn chưa đạt không được tính vào GPA tích lũy."

**Làm:**
1. `Course.cs`: sửa **1 dòng**
   ```csharp
   [Range(1, 6, ErrorMessage = "Số tín chỉ phải từ 1 đến 6")]
   ```
   thành
   ```csharp
   [Range(1, 4, ErrorMessage = "Mỗi môn tối đa 4 tín chỉ")]
   ```
2. `AcademicRules.cs`: đổi **1 giá trị**
   ```csharp
   public const bool COUNT_FAILED_COURSES_IN_GPA = false;
   ```
3. Ở terminal: **Ctrl + C** rồi chạy lại `.\run.ps1` (Visual Studio: Shift + F5 rồi F5). Mất khoảng 15–20 giây.

**Nói trong lúc chờ build:**
> "Nhóm chỉ sửa hai dòng, trong một project, bằng một ngôn ngữ. Không phải mở thêm project Frontend nào để sửa lại. Vì dữ liệu demo lưu trong bộ nhớ nên khi khởi động lại, app quay về 5 môn mẫu."

**Khi app mở lại, chỉ ra:**
- Thẻ GPA đổi từ **7.20 · Khá** thành **8.00 · Giỏi**. GPA hệ 4 đổi từ 2.80 thành 3.50.
- Môn **IT004 Cơ sở dữ liệu** (4.0 điểm) có thêm nhãn **"Không tính GPA"**.
- (Tuỳ chọn) Gửi mục **2** trong `GpaDemo.Server.http`: máy chủ cũng trả `"gpa10": 8`, vì công thức mới nằm ở cùng một hàm.
- Nhập 5 tín chỉ vào form: báo lỗi ngay **"Mỗi môn tối đa 4 tín chỉ"**, khung xem trước GPA biến mất.

### 3:40 – 4:30 · Thử "hack": bỏ qua giao diện

**Làm:** Mở `GpaDemo.Server.http`, bấm **Send Request** ở mục **3** (gửi thẳng `"credits": 5` lên API).

**Kết quả:** `400 Bad Request` với nội dung
```json
"errors": { "Credits": ["Mỗi môn tối đa 4 tín chỉ"] }
```

**Nói:**
> "Kể cả khi ai đó bỏ qua giao diện và gửi thẳng request, máy chủ vẫn chặn với đúng thông báo đó. Form ở Frontend giúp người dùng thấy lỗi sớm, còn Backend mới là lớp bảo vệ thật. Cả hai cùng lấy quy định từ một dòng code."

(Nếu còn thời gian: gửi mục **4**, máy chủ trả về đủ 4 lỗi cùng lúc.)

### 4:30 – 5:00 · Chốt (slide hình 03)

**Làm:** Chiếu slide "Quy định mới: mỗi môn tối đa 4 tín chỉ".

**Nói:**
> "Nếu dùng React, cùng yêu cầu này phải sửa ở hai nơi bằng hai ngôn ngữ, quên một bên là Frontend và Backend lệch nhau. Kiến trúc hai cách giống nhau, đều là Frontend gọi Web API. Khác biệt là với Blazor, Frontend cũng viết bằng C#, nên quy định và logic chỉ nằm ở một chỗ."

---

## 3. Sau demo

Trả hai dòng code về như cũ để lần sau demo lại từ đầu:

```csharp
// Course.cs
[Range(1, 6, ErrorMessage = "Số tín chỉ phải từ 1 đến 6")]

// AcademicRules.cs
public const bool COUNT_FAILED_COURSES_IN_GPA = true;
```

---

## 4. Số liệu để đối chiếu khi tập

| Thời điểm | GPA hệ 10 | GPA hệ 4 | Xếp loại | Tín chỉ tính GPA |
|---|---|---|---|---|
| Dữ liệu mẫu (5 môn) | 7.20 | 2.80 | Khá | 20 |
| Sau khi thêm SE347 (9.5 điểm, 4 TC) | 7.58 | 3.00 | Khá | 24 |
| Sau khi đổi quy định (khởi động lại, 5 môn mẫu) | 8.00 | 3.50 | Giỏi | 16 |

---

## 5. Câu hỏi có thể gặp

**"React cũng sinh được kiểu TypeScript tự động từ API (NSwag, OpenAPI), sao phải đổi sang Blazor?"**
> Công cụ đó đồng bộ được kiểu dữ liệu, nhưng quy định kiểm tra (ví dụ tối đa 4 tín chỉ) và logic nghiệp vụ (công thức GPA) vẫn phải viết lại bằng TypeScript. Blazor dùng chung được cả hai vì cùng là C#.

**"Đã kiểm tra ở Frontend rồi, sao Backend còn kiểm tra lại?"**
> Mã Frontend tải về máy người dùng nên có thể bị bỏ qua, như phần "hack" vừa xem. Kiểm tra ở Frontend để người dùng thấy lỗi sớm, kiểm tra ở Backend để bảo vệ dữ liệu. Với Blazor, hai lần kiểm tra này dùng chung một quy định.

**"Có quy định nào chỉ đặt được ở Backend không?"**
> Có. Ví dụ "không được thêm trùng môn trong cùng học kỳ" cần dữ liệu đã lưu, nên nằm ở `CoursesController`. Thêm `SE310` vào `HK1 2025-2026` lần nữa sẽ thấy máy chủ báo trùng (409).

**"Sao lúc sửa code phải chạy lại app?"**
> Thay đổi attribute và hằng số không áp dụng được bằng Hot Reload, nên cần build lại. Khi triển khai thật, đó chỉ là một lần build và deploy như bình thường.
