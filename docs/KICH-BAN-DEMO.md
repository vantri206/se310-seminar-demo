# Kịch bản demo đọc theo, khoảng 7 phút

**Thông điệp cần chứng minh:** Frontend và Backend dùng chung project C# `GpaDemo.Shared`, nên **sửa một chỗ trong Shared thì cả hai bên cùng đổi**, không phải sửa thêm ở Client hay Server.

Không dùng DevTools. Chỉ chuyển qua lại giữa **IDE**, **trình duyệt** và **terminal**.

**Chỉ gõ tay đúng 1 dòng code trong Shared.** Build, chạy, khởi động lại, thêm môn qua API, khôi phục dữ liệu đều làm bằng một phím trong menu của `demo.ps1`.

Quy ước:
- **🖥 Làm:** thao tác trên máy.
- **🗣 Nói:** câu đọc theo.
- **👀 Chỉ ra:** điều khán giả phải thấy.

---

## 0. Chuẩn bị trước giờ trình bày

1. Mở thư mục repo bằng IDE. Mở sẵn các tab theo thứ tự trình bày:
   1. `src/GpaDemo.Client/Pages/Home.razor`
   2. `src/GpaDemo.Client/Services/CourseApiClient.cs`
   3. `src/GpaDemo.Server/Controllers/CoursesController.cs`
   4. `src/GpaDemo.Shared/Course.cs`
   5. `src/GpaDemo.Shared/AcademicRules.cs`
2. Phóng to chữ: IDE cỡ chữ khoảng 20, trình duyệt Ctrl + `+` đến 125–150%.
3. Mở **1 terminal** trong IDE ở thư mục gốc của repo, chạy:
   ```powershell
   .\demo.ps1
   ```
   Bấm **1**. Script build, chạy app và tự mở `http://localhost:5270`. Để nguyên terminal này suốt buổi demo.
4. Kiểm tra `AcademicRules.cs` đang là `COUNT_FAILED_COURSES_IN_GPA = true`.
5. Trên web, thẻ GPA hiện **7,20 · Khá**.

### Menu của `demo.ps1`

Bấm một phím, không cần Enter. Kết quả các lần bấm được giữ lại trên terminal, nên lần trước và lần sau khi sửa nằm ngay trên dưới nhau.

| Phím | Việc | Khi nào dùng |
|---|---|---|
| **1** | Build và chạy app. App đang chạy thì tắt, build lại rồi chạy lại | Đầu buổi và **sau khi sửa Shared** |
| **2** | Gửi môn **IT003 Cấu trúc dữ liệu và giải thuật**, 4 tín chỉ, 9.5 điểm thẳng lên API, không qua web. In GPA do máy chủ tính trước và sau khi thêm | Trước và sau khi sửa Shared |
| **3** | Khôi phục 5 môn mẫu | Trước bước so sánh và khi tập lại |
| **4** | Mở trang web | Lỡ đóng tab trình duyệt |
| **5** | Tắt app | Khi cần |
| **Q** | Tắt app và thoát | Cuối buổi |

Bấm **2** nhiều lần vẫn chỉ có một môn IT003: script xoá IT003 cũ trước khi thêm lại.

---

## 1. Chạy app và giới thiệu tổng quan · 45 giây

**🖥 Làm:** Chuyển sang trình duyệt ở `http://localhost:5270`.

**🗣 Nói:**
> "Đây là demo của nhóm: Sổ tay GPA, một ứng dụng web nhỏ để sinh viên quản lý bảng điểm. Trên cùng là 4 thẻ tổng kết: GPA hệ 10, GPA hệ 4, số tín chỉ tích lũy và xếp loại. Bên trái là form thêm môn học, bên phải là bảng điểm."

**🖥 Làm:** Chuyển sang IDE, mở thư mục `src`, chỉ lần lượt 3 project.

**🗣 Nói:**
> "Solution gồm 3 project.
> `GpaDemo.Client` là Frontend, viết bằng Blazor WebAssembly. Nó chạy ngay trong trình duyệt.
> `GpaDemo.Server` là Backend, một Web API ASP.NET Core. Nó lưu dữ liệu và phục vụ luôn trang web.
> Ở giữa là `GpaDemo.Shared`, một thư viện C# mà cả Client lẫn Server cùng tham chiếu. Đây là điểm chính của demo hôm nay."

---

## 2. Giới thiệu code Frontend, Backend, Shared · 2 phút

### 2.1 Frontend: `Home.razor`

**🖥 Làm:** Mở tab `Home.razor`, để ở đầu file.

**🗣 Nói:**
> "Đây là trang chính của Frontend. Phần trên của file là HTML bình thường: thẻ `section`, `table`, form nhập liệu."

**🖥 Làm:** Cuộn xuống khối `@code` ở dòng 206.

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
> "Đây là Backend. Hàm `Add` nhận vào đúng class `Course` mà Frontend vừa gửi. Attribute `[ApiController]` làm máy chủ tự kiểm tra dữ liệu bằng các quy định trong `Course`.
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

## 3. Chạy thử web · 1 phút 15 giây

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

4. Nhập đúng rồi bấm **Lưu vào bảng điểm**:
   - Mã: `SE347`
   - Học kỳ: chọn học kỳ bất kỳ
   - Tên: `Công nghệ Web và ứng dụng`
   - Số tín chỉ: `4`
   - Điểm: `9.5`

   **👀 Chỉ ra:** thông báo đã lưu, dòng mới sáng lên trong bảng, thẻ GPA thành **7,58**.

   **🗣 Nói:**
   > "Lúc này Frontend mới gọi API. Máy chủ kiểm tra lại một lần nữa rồi mới lưu."

---

## 4. Ghi lại kết quả TRƯỚC khi sửa · 1 phút

Bước này tạo mốc để so sánh. Sau khi sửa code sẽ làm lại y hệt.

**🖥 Làm:** Trên web, bấm **Khôi phục dữ liệu mẫu**.

**👀 Chỉ ra:** thẻ GPA về **7,20 · Khá**, GPA hệ 4 là **2,80**.

**🗣 Nói:**
> "Bây giờ em không dùng giao diện nữa, mà gửi thẳng môn IT003 Cấu trúc dữ liệu và giải thuật lên API, rồi hỏi máy chủ GPA bao nhiêu."

**🖥 Làm:** Chuyển sang terminal, bấm **2**.

**👀 Chỉ ra:**
```
---------- Test #1  13:02:35 ----------
  Server GPA before : 7.20 / 10   2.80 / 4   Khá
  Added course      : IT003 Cấu trúc dữ liệu và giải thuật, 4 credits, score 9.5
  Server GPA after  : 7.58 / 10   3.00 / 4   Khá
  Press F5 in the browser and compare
------------------------------------------
```

**🖥 Làm:** Chuyển sang trình duyệt, nhấn **F5**.

**👀 Chỉ ra:** bảng có thêm môn **IT003**, thẻ GPA hiện **7,58** và **3,00**, khớp đúng số máy chủ vừa in.

**🗣 Nói:**
> "Máy chủ tính GPA 7,58, hệ 4 là 3,00. Giao diện tự tính trong trình duyệt cũng ra đúng 7,58 và 3,00, vì hai bên chạy chung một hàm `GpaCalculator`."

---

## 5. Sửa trên Shared · 45 giây

**🗣 Nói:**
> "Giả sử phòng đào tạo ban hành quy định mới: môn chưa đạt không được tính vào GPA.
> Với web thông thường, việc này phải sửa công thức ở cả Frontend lẫn Backend. Ở đây em chỉ mở project Shared."

**🖥 Làm:**

1. `AcademicRules.cs`, dòng 7: đổi `true` thành `false`.
   ```csharp
   public const bool COUNT_FAILED_COURSES_IN_GPA = false;
   ```
2. Lưu file bằng Ctrl + S.
3. Chuyển sang terminal, bấm **1**. Script tự tắt app, build lại và chạy lại.

**🗣 Nói trong lúc chờ build khoảng 15 giây:**
> "Em vừa sửa đúng một dòng, trong một project, bằng một ngôn ngữ. Em không mở file nào trong Client hay Server. Bây giờ build lại để cả hai bên nhận bản Shared mới.
> Dữ liệu demo lưu trong bộ nhớ nên sau khi khởi động lại, app quay về đúng 5 môn mẫu như lúc nãy."

---

## 6. Chứng minh cả hai bên cùng đổi · 1 phút 30 giây

Làm lại đúng các bước ở mục 4 rồi so sánh.

### 6.1 Frontend

**🖥 Làm:** Khi terminal báo `App is running`, chuyển sang trình duyệt, nhấn **F5**.

**👀 Chỉ ra:**
- Thẻ GPA đổi từ **7,20 · Khá** thành **8,00 · Giỏi**. GPA hệ 4 đổi từ **2,80** thành **3,50**.
- Môn **IT004** 4.0 điểm có thêm nhãn **"Không tính GPA"**.

**🗣 Nói:**
> "Cùng 5 môn mẫu, giao diện giờ không tính môn IT004 chưa đạt nữa, nên GPA lên 8,00, xếp loại Giỏi."

### 6.2 Backend

**🗣 Nói:**
> "Giờ em gửi lại đúng môn IT003 lên API như lúc nãy."

**🖥 Làm:** Chuyển sang terminal, bấm **2**.

**👀 Chỉ ra:** kết quả mới nằm ngay dưới kết quả lúc nãy:
```
---------- Test #1  13:02:42 ----------
  Server GPA before : 8.00 / 10   3.50 / 4   Giỏi
  Added course      : IT003 Cấu trúc dữ liệu và giải thuật, 4 credits, score 9.5
  Server GPA after  : 8.30 / 10   3.60 / 4   Giỏi
  Press F5 in the browser and compare
------------------------------------------
```
Sau khi bấm **1**, script chạy lại từ đầu nên số thứ tự lại là `Test #1`.

**🖥 Làm:** Chuyển sang trình duyệt, nhấn **F5**.

**👀 Chỉ ra:** bảng có thêm **IT003**, thẻ GPA hiện **8,30** và **3,60**, khớp đúng số máy chủ.

### 6.3 Bảng so sánh

| Kiểm tra | Ở đâu | Trước khi sửa | Sau khi sửa |
|---|---|---|---|
| GPA 5 môn mẫu | Frontend, thẻ GPA | 7,20 · 2,80 · Khá | **8,00 · 3,50 · Giỏi** |
| GPA 5 môn mẫu | Backend, phím 2 | 7.20 · 2.80 · Khá | **8.00 · 3.50 · Giỏi** |
| GPA sau khi thêm IT003 | Frontend, thẻ GPA | 7,58 · 3,00 | **8,30 · 3,60** |
| GPA sau khi thêm IT003 | Backend, phím 2 | 7.58 · 3.00 | **8.30 · 3.60** |

**🗣 Nói:**
> "Cả 4 dòng đều đổi, và lúc nào giao diện cũng khớp với máy chủ đến từng chữ số. Trong khi đó em chỉ sửa một dòng trong project Shared.
> Với web thông thường, nếu chỉ sửa công thức ở Backend mà quên Frontend, giao diện sẽ vẫn hiện 7,58 trong khi máy chủ tính 8,30. Ở đây điều đó không thể xảy ra, vì hai bên dùng chung một dòng code."

---

## 7. Tổng kết · 30 giây

**🖥 Làm:** Chiếu slide hình `hinh-minh-hoa/03-mot-quy-dinh-hai-cach.png`.

**🗣 Nói:**
> "Tóm lại, demo vừa rồi cho thấy ba điều.
> Một: Frontend viết hoàn toàn bằng C#, chạy trong trình duyệt nhờ WebAssembly.
> Hai: quy định nhập liệu và công thức GPA chỉ viết một lần, trong project Shared.
> Ba: khi quy định thay đổi, chỉ sửa Shared là cả giao diện lẫn máy chủ cùng đổi, cùng một kết quả."

---

## 8. Ưu điểm so với web thông thường · 1 phút

Web thông thường ở đây là Frontend viết bằng JavaScript hoặc TypeScript như React, Angular, Vue, còn Backend viết bằng ngôn ngữ khác như C#.

**🗣 Nói:**
> "So với cách làm web thông thường, Blazor WebAssembly có những ưu điểm sau."

| Tiêu chí | React + ASP.NET | Blazor WebAssembly + ASP.NET |
|---|---|---|
| Ngôn ngữ | TypeScript ở Frontend, C# ở Backend | **Một ngôn ngữ C#** cho cả hai |
| Quy định nhập liệu | Viết hai lần, mỗi bên một bản, dễ lệch nhau | **Viết một lần** trong Shared, hai bên dùng chung |
| Logic nghiệp vụ như công thức GPA | Muốn tính ở trình duyệt thì phải viết lại bằng TypeScript | **Dùng lại nguyên hàm C#** |
| Kiểu dữ liệu giữa hai bên | Giữ đồng bộ bằng tay hoặc dùng công cụ sinh code | Cùng một class. Đổi tên thuộc tính thì **build báo lỗi ở cả hai bên** |
| Khi quy định thay đổi | Sửa 2 nơi, 2 ngôn ngữ, quên một nơi là lỗi | **Sửa 1 nơi**, như vừa demo |
| Thư viện | Hai hệ sinh thái npm và NuGet | Dùng được thư viện .NET ở cả Frontend |
| Kỹ năng nhóm | Cần người biết cả JavaScript lẫn C# | Lập trình viên .NET làm được cả Frontend |

**🗣 Nói:**
> "Ưu điểm lớn nhất chính là điều vừa demo: một ngôn ngữ, một chỗ viết quy định, nên Frontend và Backend luôn đồng bộ. Ngoài ra nhóm phát triển chỉ cần biết C#, dùng chung thư viện .NET, và trình biên dịch phát hiện ngay khi hai bên không khớp."

### Hạn chế, để trả lời nếu bị hỏi

- **Lần tải đầu nặng hơn:** trình duyệt phải tải .NET runtime và các DLL, khoảng vài MB. Các lần sau được cache nên nhanh.
- **SEO:** trang được dựng bằng mã chạy trong trình duyệt nên công cụ tìm kiếm khó đọc, trừ khi bật prerender phía máy chủ.
- **Hệ sinh thái giao diện** như thư viện component, tài liệu, cộng đồng nhỏ hơn React.
- **Mã Frontend vẫn tải về máy người dùng** nên không được đặt khoá API hay mật khẩu ở Client. Backend vẫn phải kiểm tra lại dữ liệu.

---

## 9. Sau demo

Trả dòng code về như cũ để lần sau demo lại từ đầu:

```csharp
public const bool COUNT_FAILED_COURSES_IN_GPA = true;
```

Sau đó ở terminal bấm **1** để chạy lại với quy định gốc, hoặc bấm **Q** để tắt app và thoát.

---

## 10. Số liệu để đối chiếu khi tập

| Thời điểm | GPA hệ 10 | GPA hệ 4 | Xếp loại |
|---|---|---|---|
| Quy định gốc, 5 môn mẫu | 7.20 | 2.80 | Khá |
| Quy định gốc, thêm SE347 hoặc IT003 9.5 điểm 4 tín chỉ | 7.58 | 3.00 | Khá |
| Quy định mới, 5 môn mẫu | 8.00 | 3.50 | Giỏi |
| Quy định mới, thêm IT003 | 8.30 | 3.60 | Giỏi |

Trình duyệt tiếng Việt hiển thị số thập phân bằng dấu phẩy: 7,20. Terminal dùng dấu chấm: 7.20.

---

## 11. Câu hỏi có thể gặp

**"React cũng sinh được kiểu TypeScript tự động từ API bằng NSwag hay OpenAPI, sao phải đổi sang Blazor?"**
> Công cụ đó đồng bộ được kiểu dữ liệu, nhưng quy định kiểm tra và logic nghiệp vụ như công thức GPA vẫn phải viết lại bằng TypeScript. Blazor dùng chung được cả hai vì cùng là C#.

**"Đã kiểm tra ở Frontend rồi, sao Backend còn kiểm tra lại?"**
> Mã Frontend tải về máy người dùng nên có thể bị bỏ qua, ví dụ gửi thẳng request lên API như phím 2 vừa làm. Kiểm tra ở Frontend để người dùng thấy lỗi sớm, kiểm tra ở Backend để bảo vệ dữ liệu. Với Blazor, hai lần kiểm tra này dùng chung một quy định.

**"Làm sao biết GPA trên giao diện do trình duyệt tự tính, không phải lấy từ máy chủ?"**
> Khi gõ điểm vào form, khung "GPA nếu thêm môn này" đổi ngay dù chưa bấm Lưu, tức là chưa gửi gì lên máy chủ.

**"Có quy định nào chỉ đặt được ở Backend không?"**
> Có. Ví dụ không được thêm trùng môn trong cùng học kỳ, vì cần dữ liệu đã lưu, nên nằm ở `CoursesController`. Thêm `SE310` vào `HK1 2025-2026` lần nữa sẽ thấy máy chủ báo trùng.

**"Sao lúc sửa code phải chạy lại app?"**
> Thay đổi hằng số không áp dụng được bằng Hot Reload, nên cần build lại. Khi triển khai thật, đó chỉ là một lần build và deploy như bình thường.
