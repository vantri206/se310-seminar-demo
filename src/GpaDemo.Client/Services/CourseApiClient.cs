using System.Net.Http.Json;
using GpaDemo.Shared;

namespace GpaDemo.Client.Services;

public sealed record ApiResult<T>(bool Ok, T? Data, IReadOnlyList<string> Errors, int StatusCode);

public sealed class CourseApiClient(HttpClient http)
{
    private const string BASE_URL = "api/courses";

    public async Task<List<Course>> GetAllAsync() =>
        await http.GetFromJsonAsync<List<Course>>(BASE_URL) ?? [];

    public async Task<ApiResult<Course>> AddAsync(Course course)
    {
        var response = await http.PostAsJsonAsync(BASE_URL, course);
        if (response.IsSuccessStatusCode)
        {
            var saved = await response.Content.ReadFromJsonAsync<Course>();
            return new ApiResult<Course>(true, saved, [], (int)response.StatusCode);
        }

        return new ApiResult<Course>(false, default, await ReadErrorsAsync(response), (int)response.StatusCode);
    }

    public async Task<bool> DeleteAsync(Guid id) =>
        (await http.DeleteAsync($"{BASE_URL}/{id}")).IsSuccessStatusCode;

    public async Task ResetAsync() =>
        (await http.PostAsync($"{BASE_URL}/reset", null)).EnsureSuccessStatusCode();

    private static async Task<IReadOnlyList<string>> ReadErrorsAsync(HttpResponseMessage response)
    {
        try
        {
            var problem = await response.Content.ReadFromJsonAsync<ProblemDto>();
            if (problem?.Errors is { Count: > 0 } errors)
            {
                return errors.SelectMany(e => e.Value).Distinct().ToList();
            }

            if (!string.IsNullOrWhiteSpace(problem?.Detail))
            {
                return [problem.Detail];
            }

            if (!string.IsNullOrWhiteSpace(problem?.Title))
            {
                return [problem.Title];
            }
        }
        catch (Exception ex)
        {
            Console.WriteLine($"[CourseApiClient] Could not read error body: {ex.Message}");
        }

        return [$"Máy chủ trả về mã lỗi {(int)response.StatusCode}"];
    }

    private sealed class ProblemDto
    {
        public string? Title { get; set; }
        public string? Detail { get; set; }
        public Dictionary<string, string[]>? Errors { get; set; }
    }
}
