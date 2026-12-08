using GpaDemo.Shared;

namespace GpaDemo.Server.Services;

public sealed class CourseStore
{
    private readonly object _lock = new();
    private readonly List<Course> _courses = [];

    public CourseStore() => Reset();

    public IReadOnlyList<Course> GetAll()
    {
        lock (_lock)
        {
            return _courses.ToList();
        }
    }

    public bool Exists(string code, string semester)
    {
        lock (_lock)
        {
            return _courses.Any(c =>
                string.Equals(c.Code, code, StringComparison.OrdinalIgnoreCase) && c.Semester == semester);
        }
    }

    public void Add(Course course)
    {
        lock (_lock)
        {
            _courses.Add(course);
        }
    }

    public bool Remove(Guid id)
    {
        lock (_lock)
        {
            return _courses.RemoveAll(c => c.Id == id) > 0;
        }
    }

    public void Reset()
    {
        lock (_lock)
        {
            _courses.Clear();
            _courses.AddRange(
            [
                CreateCourse("IT001", "Nhập môn lập trình", "HK1 2024-2025", 4, 9.0),
                CreateCourse("MA006", "Giải tích", "HK1 2024-2025", 4, 6.5),
                CreateCourse("IT004", "Cơ sở dữ liệu", "HK2 2024-2025", 4, 4.0),
                CreateCourse("SE104", "Nhập môn công nghệ phần mềm", "HK2 2024-2025", 4, 8.0),
                CreateCourse("SE310", "Công nghệ .NET", "HK1 2025-2026", 4, 8.5),
            ]);
        }
    }

    private static Course CreateCourse(string code, string name, string semester, int credits, double score) => new()
    {
        Code = code,
        Name = name,
        Semester = semester,
        Credits = credits,
        Score = score,
    };
}
