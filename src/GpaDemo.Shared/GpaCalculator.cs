namespace GpaDemo.Shared;

public record GpaSummary(
    double Gpa10,
    double Gpa4,
    int GpaCredits,
    int EarnedCredits,
    int CourseCount,
    string Classification);

public record LetterGrade(string Letter, double Gpa4);

public static class GpaCalculator
{
    public static GpaSummary Summarize(IEnumerable<Course> courses)
    {
        var graded = courses.Where(c => c.Score.HasValue).ToList();
        var counted = graded
            .Where(c => AcademicRules.COUNT_FAILED_COURSES_IN_GPA || c.Score >= AcademicRules.PASSING_SCORE)
            .ToList();

        var gpaCredits = counted.Sum(c => c.Credits);
        var gpa10 = gpaCredits == 0 ? 0 : counted.Sum(c => c.Score!.Value * c.Credits) / gpaCredits;
        var gpa4 = gpaCredits == 0 ? 0 : counted.Sum(c => ToLetterGrade(c.Score!.Value).Gpa4 * c.Credits) / gpaCredits;
        var earnedCredits = graded.Where(c => c.Score >= AcademicRules.PASSING_SCORE).Sum(c => c.Credits);

        return new GpaSummary(
            Math.Round(gpa10, 2),
            Math.Round(gpa4, 2),
            gpaCredits,
            earnedCredits,
            graded.Count,
            Classify(gpa10, gpaCredits));
    }

    public static LetterGrade ToLetterGrade(double score) => score switch
    {
        >= 8.5 => new LetterGrade("A", 4.0),
        >= 8.0 => new LetterGrade("B+", 3.5),
        >= 7.0 => new LetterGrade("B", 3.0),
        >= 6.5 => new LetterGrade("C+", 2.5),
        >= 5.5 => new LetterGrade("C", 2.0),
        >= AcademicRules.PASSING_SCORE => new LetterGrade("D+", 1.5),
        _ => new LetterGrade("F", 0.0),
    };

    public static string Classify(double gpa10, int gpaCredits) => gpaCredits == 0
        ? "Chưa có dữ liệu"
        : gpa10 switch
        {
            >= 9.0 => "Xuất sắc",
            >= 8.0 => "Giỏi",
            >= 7.0 => "Khá",
            >= 5.0 => "Trung bình",
            _ => "Yếu",
        };
}
