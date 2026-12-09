# Kịch bản demo (đọc theo, khoảng 7 phút)

**Thông điệp cần chứng minh:** Frontend và Backend dùng chung một project C# (`GpaDemo.Shared`), nên **sửa một chỗ trong Shared thì cả hai bên cùng đổi**, không phải sửa thêm ở Client hay Server.

Không dùng DevTools (F12). Chỉ chuyển qua lại giữa **IDE**, **trình duyệt** và **terminal**.

**Chỉ gõ tay đúng 2 dòng code trong Shared.** Mọi việc còn lại (build, chạy, khởi động lại, gọi API, khôi phục dữ liệu) đều làm bằng một phím trong menu của `demo.ps1`.

Quy ước trong kịch bản:
- **🖥 Làm:** thao tác trên máy.
- **🗣 Nói:** câu đọc theo.
- **👀 Chỉ ra:** điều khán giả phải thấy được.

---

## 0. Chuẩn bị (trước giờ trình bày)

1. Mở thư mục repo bằng IDE. Mở sẵn các tab theo thứ tự sẽ trình bày:
   1. `src/GpaDemo.Client/Pages/Home.razor`
   2. `src/GpaDemo.Client/Services/CourseApiClient.cs`
   3. `src/GpaDemo.Server/Controllers/CoursesController.cs`
   4. `src/GpaDemo.Shared/Course.cs`
   5. `src/GpaDemo.Shared/AcademicRules.cs`
2. Phóng to chữ:
   - IDE: cỡ chữ khoảng 20.
   - Trình duyệt: Ctrl + `+` đến 125–150%.
3. Mở **1 terminal** trong IDE ở thư mục gốc của repo, chạy:
   ```powershell
   .\demo.ps1
   ```
   Bấm **1** để build và chạy app trước giờ trình bày. Trình duyệt tự mở `http://localhost:5270`. Để nguyên terminal này suốt buổi demo.
4. Kiểm tra code đang ở quy định gốc: `[Range(1, 6, …)]` và `COUNT_FAILED_COURSES_IN_GPA = true`.
5. Trên web, kiểm tra thẻ GPA hiện **7,20 · Khá**.

### Menu của `demo.ps1`

Mỗi thao tác chỉ cần bấm một phím, không cần Enter. Kết quả các lần bấm được giữ lại trên terminal, nên kết quả **trước** và **sau** khi sửa nằm ngay trên dưới nhau để so sánh.

| Phím | Việc | Khi nào dùng |
|---|---|---|
| **1** | Build và chạy app. Nếu app đang chạy thì tắt, build lại rồi chạy lại | Đầu buổi, và **sau khi sửa Shared** |
| **2** | Kiểm tra máy chủ: hỏi GPA do máy chủ tính, rồi gửi thẳng một môn 5 tín chỉ lên API, **không đi qua web** | Trước và sau khi sửa Shared |
| **3** | Khôi phục 5 môn mẫu | Trước bước so sánh, và khi tập lại |
| **4** | Mở trang web | Lỡ đóng tab trình duyệt |
| **5** | Tắt app | Khi cần |
| **Q** | Thoát menu, đồng thời tắt app | Cuối buổi |

Phím **2** in ra như sau (đây là kết quả với quy định gốc):
```
---------- Server check #1 (12:43:11) ----------
  GPA computed by server : 7.2 / 10, 2.8 / 4, Khá
  Credits counted in GPA : 20 (5 courses)
  Send 5-credit course   : SE999, 5 credits, score 9.5 (straight to the API, no web UI)
  Server response        : ACCEPTED (HTTP 200)
                           (test course removed again, data unchanged)
------------------------------------------------
```
Nếu máy chủ nhận môn thử, script tự xoá môn đó ngay, nên dữ liệu trên web không bị lệch.

---

## 1. Chạy app và giới thiệu tổng quan (~45 giây)

**🖥 Làm:** Chuyển sang trình duyệt ở `http://localhost:5270` (app đã chạy sẵn bằng phím **1** lúc chuẩn bị).

**🗣 Nói:**
> "Đây là demo của nhóm: Sổ tay GPA, một ứng dụng web nhỏ để sinh viên quản lý bảng điểm. Trên cùng là 4 thẻ tổng kết: GPA hệ 10, GPA hệ 4, số tín chỉ tích lũy và số môn. Bên trái là form thêm môn học, bên phải là bảng điểm."

**🖥 Làm:** Chuyển sang IDE, mở thư mục `src`, chỉ lần lượt 3 project.

**🗣 Nói:**
> "Solution gồm 3 project.
> `GpaDemo.Client` là Frontend, viết bằng Blazor WebAssembly. Nó chạy ngay trong trình duyệt.
> `GpaDemo.Server` là Backend, một Web API ASP.NET Core. Nó lưu dữ liệu và phục vụ luôn trang web.
> Ở giữa là `GpaDemo.Shared`, một thư viện C# mà cả Client lẫn Server cùng tham chiếu. Đây là điểm chính của demo hôm nay."

---

## 2. Giới thiệu code Frontend, Backend, Shared (~2 phút)

### 2.1 Frontend: `Home.razor`

**🖥 Làm:** Mở tab `Home.razor`, để ở đầu file.

**🗣 Nói:**
> "Đây là toàn bộ trang chính của Frontend. Phần trên của file là HTML bình thường: thẻ `section`, `table`, form nhập liệu."

**🖥 Làm:** Cuộn xuống khối `@code` (dòng 206).

**🗣 Nói:**
> "Còn đây là logic của giao diện: danh sách môn học, hàm thêm, hàm xoá, hàm tải dữ liệu. Tất cả viết bằng C#, không có dòng JavaScript nào.
> File này viết bằng Razor, tức là HTML trộn với C#. Khi build, nó được biên dịch thành file DLL của .NET. Lúc mở trang, trình duyệt tải về .NET runtime đã được biên dịch sang WebAssembly, cùng với các DLL đó. Nhờ vậy mã C# này chạy thẳng trong trình duyệt, giống như JavaScript."

**🖥 Làm:** Chỉ 2 dòng:
- Dòng 56: `<DataAnnotationsValidator />`
- Dòng 216: `GpaCalculator.Summarize(_courses)`

**🗣 Nói:**
> "Có hai dòng cần nhớ. Dòng 56 bảo form tự kiểm tra dữ liệu theo quy định khai báo trong class `Course`. Dòng 216 tính GPA ngay trong trình duyệt bằng hàm `GpaCalculator`. Cả `Course` lẫn `GpaCalculator` đều không nằm ở Frontend. Chúng nằm trong project Shared."

**🖥 Làm:** Mở tab `CourseApiClient.cs`, chỉ dòng 17: `http.PostAsJsonAsync(BASE_URL, course)`.

**🗣 Nói:**
> "Khi bấm Lưu, Frontend gửi chính đối tượng `Course` này lên API bằng `HttpClient`, cũng là C#."

### 2.2 Backend: `CoursesController.cs`

**🖥 Làm:** Mở tab `CoursesController.cs`. Chỉ dòng 7 `[ApiController]`, dòng 15 `Add(Course course)`, dòng 37 `GetSummary()`.

**🗣 Nói:**
> "Đây là Backend. Hàm `Add` nhận vào đúng class `Course` mà Frontend vừa gửi. Attribute `[ApiController]` ở dòng 7 làm máy chủ tự kiểm tra dữ liệu bằng các quy định trong `Course`. Dữ liệu sai sẽ bị trả lỗi 400 trước khi vào hàm, nên trong hàm không có dòng `if` kiểm tra nào.
> Dòng 37 là API trả về GPA. Nó gọi đúng hàm `GpaCalculator.Summarize` mà Frontend dùng."

### 2.3 Shared: `Course.cs` và `AcademicRules.cs`

**🖥 Làm:** Mở tab `Course.cs`. Chỉ các attribute `[Required]`, `[RegularExpression]`, `[Range]`.

**🗣 Nói:**
> "Đây là nơi quy định nhập liệu được viết, và chỉ viết một lần. Mã môn phải có dạng như SE310. Số tín chỉ từ 1 đến 6. Điểm từ 0 đến 10."

**🖥 Làm:** Mở tab `AcademicRules.cs`.

**🗣 Nói:**
> "Còn đây là quy chế đào tạo: 5 điểm là đạt, và hiện tại môn chưa đạt vẫn được tính vào GPA.
> Tóm lại, Frontend và Backend không ai tự viết quy định riêng. Cả hai cùng đọc từ project Shared."

---

## 3. Chạy thử web (~1 phút 15 giây)

**🖥 Làm:** Chuyển sang trình duyệt.

1. Ở form **Thêm môn học**, gõ điểm `9.5`.

   **👀 Chỉ ra:** khung **"GPA nếu thêm môn này"** hiện ngay **7,58 ▲ 0,38**.

   **🗣 Nói:**
   > "Em chưa bấm Lưu, nhưng GPA xem trước đã đổi ngay khi gõ. Phép tính này chạy trên máy em, chưa gửi gì lên máy chủ."

2. Gõ mã môn `se3`.

   **👀 Chỉ ra:** báo lỗi *"Mã môn gồm 2–4 chữ in hoa và 3 chữ số, ví dụ SE310"*.

3. Gõ điểm `12`.

   **👀 Chỉ ra:** báo lỗi *"Điểm phải từ 0 đến 10"*.

   **🗣 Nói:**
   > "Báo lỗi cũng hiện ngay khi gõ, với đúng câu chữ viết trong `Course.cs` lúc nãy."

4. Nhập đúng:
   - Mã: `SE347`
   - Học kỳ: chọn một học kỳ bất kỳ
   - Tên: `Công nghệ Web và ứng dụng`
   - Số tín chỉ: `4`
   - Điểm: `9.5`

   Bấm **Lưu vào bảng điểm**.

   **👀 Chỉ ra:** thông báo đã lưu, dòng mới sáng lên trong bảng, thẻ GPA thành **7,58**.

   **🗣 Nói:**
   > "Lúc này Frontend mới gọi API. Máy chủ kiểm tra lại một lần nữa rồi mới lưu."

---

## 4. Ghi lại trạng thái TRƯỚC khi sửa (~45 giây)

Bước này tạo mốc để so sánh. Sau khi sửa code sẽ làm lại y hệt.

**🖥 Làm:** Trên web, bấm **Khôi phục dữ liệu mẫu**.

**👀 Chỉ ra (Frontend):** thẻ GPA về **7,20 · Khá**, GPA hệ 4 là **2,80**.

**🗣 Nói:**
> "Bây giờ em hỏi thẳng máy chủ, không qua giao diện."

**🖥 Làm:** Chuyển sang terminal, bấm **2**.

**👀 Chỉ ra (Backend):**
```
  GPA computed by server : 7.2 / 10, 2.8 / 4, Khá
  Credits counted in GPA : 20 (5 courses)
  ...
  Server response        : ACCEPTED (HTTP 200)
```

**🗣 Nói:**
> "Đây là trạng thái hiện tại, cùng 5 môn mẫu. Giao diện và máy chủ đều tính GPA 7,2, xếp loại Khá. Em gửi thẳng một môn 5 tín chỉ lên API thì máy chủ nhận, vì quy định hiện tại cho phép từ 1 đến 6."

---

## 5. Sửa trên Shared (~1 phút)

**🗣 Nói:**
> "Giả sử phòng đào tạo ban hành hai quy định mới. Một: mỗi môn tối đa 4 tín chỉ. Hai: môn chưa đạt không được tính vào GPA.
> Với web thông thường, việc này phải sửa cả Frontend lẫn Backend. Ở đây em chỉ mở project Shared."

**🖥 Làm:**

1. `Course.cs`, dòng 20. Sửa
   ```csharp
   [Range(1, 6, ErrorMessage = "Số tín chỉ phải từ 1 đến 6")]
   ```
   thành
   ```csharp
   [Range(1, 4, ErrorMessage = "Mỗi môn tối đa 4 tín chỉ")]
   ```
2. `AcademicRules.cs`, dòng 7. Đổi `true` thành `false`:
   ```csharp
   public const bool COUNT_FAILED_COURSES_IN_GPA = false;
   ```
3. Lưu cả hai file (Ctrl + S).
4. Chuyển sang terminal, bấm **1**. Script tự tắt app, build lại và chạy lại.

**🗣 Nói trong lúc chờ build (~15 giây):**
> "Em vừa sửa đúng hai dòng, trong một project, bằng một ngôn ngữ. Em không mở file nào trong Client hay Server. Bây giờ build lại để cả hai bên nhận bản Shared mới.
> Dữ liệu demo lưu trong bộ nhớ nên sau khi khởi động lại, app quay về đúng 5 môn mẫu như lúc nãy."

---

## 6. Chứng minh cả hai bên cùng đổi (~1 phút 30 giây)

Làm lại đúng các bước ở mục 4, cùng 5 môn mẫu, rồi so sánh.

### 6.1 Frontend (trình duyệt)

**🖥 Làm:** Khi terminal báo `App is running`, chuyển sang trình duyệt, nhấn **F5**.

**👀 Chỉ ra:**
- Thẻ GPA đổi từ **7,20 · Khá** thành **8,00 · Giỏi**. GPA hệ 4 đổi từ **2,80** thành **3,50**.
- Môn **IT004** (4.0 điểm) có thêm nhãn **"Không tính GPA"**.

**🖥 Làm:** Ở form, gõ `5` vào ô **Số tín chỉ**. Không bấm Lưu.

**👀 Chỉ ra:** báo lỗi ngay **"Mỗi môn tối đa 4 tín chỉ"**.

**🗣 Nói:**
> "Giao diện đã áp dụng quy định mới. Lỗi hiện ra khi em chưa bấm Lưu, tức là chưa gửi gì lên máy chủ. Phần kiểm tra này chạy trong trình duyệt, bằng chính dòng code em vừa sửa trong Shared."

### 6.2 Backend (terminal)

**🗣 Nói:**
> "Giờ em bỏ qua giao diện, hỏi thẳng máy chủ bằng đúng thao tác lúc nãy."

**🖥 Làm:** Chuyển sang terminal, bấm **2**.

**👀 Chỉ ra:** kết quả mới nằm ngay dưới kết quả lúc nãy (`Server check #1` ở trên, `Server check #2` ở dưới):
```
---------- Server check #2 ----------
  GPA computed by server : 8 / 10, 3.5 / 4, Giỏi
  Credits counted in GPA : 16 (5 courses)
  Send 5-credit course   : SE999, 5 credits, score 9.5 (straight to the API, no web UI)
  Server response        : REJECTED (HTTP 400)
                           Credits: Mỗi môn tối đa 4 tín chỉ
```
Máy chủ **từ chối** môn 5 tín chỉ, với đúng câu chữ trong `Course.cs`.

**🗣 Nói:**
> "Lần kiểm tra số 1 trước khi sửa: GPA 7,2, Khá, máy chủ nhận môn 5 tín chỉ. Lần số 2 sau khi sửa: GPA 8, Giỏi, máy chủ từ chối với đúng câu em vừa viết trong Shared."

### 6.3 Bảng so sánh (nói kèm, có thể chiếu)

| Kiểm tra | Ở đâu | Trước khi sửa | Sau khi sửa |
|---|---|---|---|
| GPA của 5 môn mẫu | Frontend (thẻ GPA) | 7,20 · Khá | **8,00 · Giỏi** |
| GPA của 5 môn mẫu | Backend (phím 2) | 7.2, Khá | **8, Giỏi** |
| Môn 5 tín chỉ | Frontend (gõ vào form) | Không báo lỗi | **"Mỗi môn tối đa 4 tín chỉ"** |
| Môn 5 tín chỉ | Backend (phím 2) | `ACCEPTED (HTTP 200)` | **`REJECTED (HTTP 400)`, "Mỗi môn tối đa 4 tín chỉ"** |

**🗣 Nói:**
> "Cả 4 ô đều đổi. Giao diện và máy chủ cùng ra GPA 8, cùng xếp loại Giỏi, cùng chặn môn 5 tín chỉ với đúng một câu thông báo. Trong khi đó em chỉ sửa hai dòng trong project Shared.
> Kiểm tra ở giao diện giúp người dùng thấy lỗi ngay. Kiểm tra ở máy chủ là lớp bảo vệ thật, kể cả khi có người bỏ qua giao diện như em vừa làm. Hai lớp này không bao giờ lệch nhau, vì chúng dùng chung một dòng code."

---

## 7. Tổng kết (~30 giây)

**🖥 Làm:** Chiếu slide hình `hinh-minh-hoa/03-mot-quy-dinh-hai-cach.png`.

**🗣 Nói:**
> "Tóm lại, demo vừa rồi cho thấy ba điều.
> Một: Frontend viết hoàn toàn bằng C#, chạy trong trình duyệt nhờ WebAssembly.
> Hai: quy định nhập liệu và công thức GPA chỉ viết một lần, trong project Shared.
> Ba: khi quy định thay đổi, chỉ sửa Shared là cả giao diện lẫn máy chủ cùng đổi, cùng một kết quả, cùng một thông báo lỗi."

---

## 8. Ưu điểm so với web thông thường (~1 phút)

"Web thông thường" ở đây là Frontend viết bằng JavaScript/TypeScript (React, Angular, Vue), Backend viết bằng ngôn ngữ khác (ví dụ C#).

**🗣 Nói:**
> "So với cách làm web thông thường, Blazor WebAssembly có những ưu điểm sau."

| Tiêu chí | Web thông thường (React + ASP.NET) | Blazor WebAssembly + ASP.NET |
|---|---|---|
| Ngôn ngữ | Hai ngôn ngữ: TypeScript ở Frontend, C# ở Backend | **Một ngôn ngữ C#** cho cả hai |
| Quy định nhập liệu | Viết hai lần, mỗi bên một bản, dễ lệch nhau | **Viết một lần** trong Shared, hai bên dùng chung |
| Logic nghiệp vụ (công thức GPA) | Muốn tính ở trình duyệt thì phải viết lại bằng TypeScript | **Dùng lại nguyên hàm C#** |
| Kiểu dữ liệu giữa hai bên | Phải giữ đồng bộ bằng tay hoặc dùng công cụ sinh code | Cùng một class. Đổi tên thuộc tính thì **build báo lỗi ở cả hai bên** |
| Khi quy định thay đổi | Sửa 2 nơi, 2 ngôn ngữ, quên một nơi là lỗi | **Sửa 1 nơi**, như vừa demo |
| Thư viện | Hai hệ sinh thái (npm và NuGet) | Dùng được thư viện .NET ở cả Frontend |
| Kỹ năng nhóm | Cần người biết cả JavaScript lẫn C# | Lập trình viên .NET làm được cả Frontend |

**🗣 Nói:**
> "Ưu điểm lớn nhất chính là điều vừa demo: một ngôn ngữ, một chỗ viết quy định, nên Frontend và Backend luôn đồng bộ. Ngoài ra nhóm phát triển chỉ cần biết C#, dùng chung thư viện .NET, và trình biên dịch phát hiện ngay khi hai bên không khớp."

### Hạn chế (để trả lời nếu bị hỏi, không cần nói chủ động)

- **Lần tải đầu nặng hơn:** trình duyệt phải tải .NET runtime và các DLL (vài MB). Các lần sau được cache nên nhanh.
- **SEO:** trang được dựng bằng mã chạy trong trình duyệt nên công cụ tìm kiếm khó đọc, trừ khi bật prerender phía máy chủ.
- **Hệ sinh thái giao diện** (thư viện component, tài liệu, cộng đồng) nhỏ hơn React.
- **Mã Frontend vẫn tải về máy người dùng** nên không được đặt bí mật (khoá API, mật khẩu) ở Client. Backend vẫn phải kiểm tra lại, như phần chứng minh ở mục 6.2.

---

## 9. Sau demo

Trả hai dòng code về như cũ để lần sau demo lại từ đầu:

```csharp
// Course.cs
[Range(1, 6, ErrorMessage = "Số tín chỉ phải từ 1 đến 6")]

// AcademicRules.cs
public const bool COUNT_FAILED_COURSES_IN_GPA = true;
```

Sau đó ở terminal bấm **1** để chạy lại với quy định gốc, hoặc bấm **Q** để thoát và tắt app.

---

## 10. Số liệu để đối chiếu khi tập

| Thời điểm | GPA hệ 10 | GPA hệ 4 | Xếp loại | Tín chỉ tính GPA |
|---|---|---|---|---|
| Dữ liệu mẫu (5 môn) | 7.20 | 2.80 | Khá | 20 |
| Sau khi thêm SE347 (9.5 điểm, 4 TC) | 7.58 | 3.00 | Khá | 24 |
| Sau khi đổi quy định (khởi động lại, 5 môn mẫu) | 8.00 | 3.50 | Giỏi | 16 |

Trình duyệt tiếng Việt hiển thị số thập phân bằng dấu phẩy (7,20). Terminal dùng dấu chấm (7.2).

---

## 11. Câu hỏi có thể gặp

**"React cũng sinh được kiểu TypeScript tự động từ API (NSwag, OpenAPI), sao phải đổi sang Blazor?"**
> Công cụ đó đồng bộ được kiểu dữ liệu, nhưng quy định kiểm tra (ví dụ tối đa 4 tín chỉ) và logic nghiệp vụ (công thức GPA) vẫn phải viết lại bằng TypeScript. Blazor dùng chung được cả hai vì cùng là C#.

**"Đã kiểm tra ở Frontend rồi, sao Backend còn kiểm tra lại?"**
> Mã Frontend tải về máy người dùng nên có thể bị bỏ qua, như phím 2 của `demo.ps1` vừa làm. Kiểm tra ở Frontend để người dùng thấy lỗi sớm, kiểm tra ở Backend để bảo vệ dữ liệu. Với Blazor, hai lần kiểm tra này dùng chung một quy định.

**"Làm sao biết phần kiểm tra ở Frontend thật sự chạy trong trình duyệt?"**
> Lỗi "Mỗi môn tối đa 4 tín chỉ" hiện ra khi chưa bấm Lưu, tức là chưa có request nào gửi lên máy chủ. GPA xem trước cũng đổi ngay khi gõ điểm.

**"Có quy định nào chỉ đặt được ở Backend không?"**
> Có. Ví dụ "không được thêm trùng môn trong cùng học kỳ" cần dữ liệu đã lưu, nên nằm ở `CoursesController`. Thêm `SE310` vào `HK1 2025-2026` lần nữa sẽ thấy máy chủ báo trùng (409).

**"Sao lúc sửa code phải chạy lại app?"**
> Thay đổi attribute và hằng số không áp dụng được bằng Hot Reload, nên cần build lại. Khi triển khai thật, đó chỉ là một lần build và deploy như bình thường.
