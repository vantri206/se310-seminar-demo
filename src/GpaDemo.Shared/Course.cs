using System.ComponentModel.DataAnnotations;

namespace GpaDemo.Shared;

public class Course
{
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required(ErrorMessage = "Vui lòng nhập mã môn")]
    [RegularExpression(@"^[A-Z]{2,4}\d{3}$", ErrorMessage = "Mã môn gồm 2–4 chữ in hoa và 3 chữ số, ví dụ SE310")]
    public string Code { get; set; } = "";

    [Required(ErrorMessage = "Vui lòng nhập tên môn")]
    [StringLength(60, ErrorMessage = "Tên môn tối đa 60 ký tự")]
    public string Name { get; set; } = "";

    [Required(ErrorMessage = "Vui lòng chọn học kỳ")]
    public string Semester { get; set; } = "";

    [Range(1, 6, ErrorMessage = "Số tín chỉ phải từ 1 đến 6")]
    public int Credits { get; set; } = 4;

    [Required(ErrorMessage = "Vui lòng nhập điểm")]
    [Range(0, 10, ErrorMessage = "Điểm phải từ 0 đến 10")]
    public double? Score { get; set; }
}
