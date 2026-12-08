namespace GpaDemo.Shared;

public static class AcademicRules
{
    public const double PASSING_SCORE = 5.0;

    public const bool COUNT_FAILED_COURSES_IN_GPA = true;

    public static bool ExcludesFailedCourses => !COUNT_FAILED_COURSES_IN_GPA;

    public static readonly IReadOnlyList<string> Semesters =
    [
        "HK1 2024-2025",
        "HK2 2024-2025",
        "HK1 2025-2026",
        "HK2 2025-2026",
    ];
}
