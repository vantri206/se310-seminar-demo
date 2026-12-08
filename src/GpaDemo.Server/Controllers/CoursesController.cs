using GpaDemo.Server.Services;
using GpaDemo.Shared;
using Microsoft.AspNetCore.Mvc;

namespace GpaDemo.Server.Controllers;

[ApiController]
[Route("api/courses")]
public class CoursesController(CourseStore store, ILogger<CoursesController> logger) : ControllerBase
{
    [HttpGet]
    public IReadOnlyList<Course> GetAll() => store.GetAll();

    [HttpPost]
    public ActionResult<Course> Add(Course course)
    {
        if (store.Exists(course.Code, course.Semester))
        {
            return Conflict(new ProblemDetails
            {
                Title = "Môn học bị trùng",
                Detail = $"Môn {course.Code} đã có trong {course.Semester}.",
            });
        }

        course.Id = Guid.NewGuid();
        store.Add(course);
        logger.LogInformation("[CoursesController] Added {Code} ({Credits} credits, score {Score})",
            course.Code, course.Credits, course.Score);
        return Ok(course);
    }

    [HttpDelete("{id:guid}")]
    public IActionResult Remove(Guid id) => store.Remove(id) ? NoContent() : NotFound();

    [HttpGet("summary")]
    public GpaSummary GetSummary() => GpaCalculator.Summarize(store.GetAll());

    [HttpPost("reset")]
    public IActionResult Reset()
    {
        store.Reset();
        logger.LogInformation("[CoursesController] Demo data reset");
        return NoContent();
    }
}
