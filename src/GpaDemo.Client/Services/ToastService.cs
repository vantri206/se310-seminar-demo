namespace GpaDemo.Client.Services;

public enum ToastKind
{
    Success,
    Error,
    Info,
}

public sealed record ToastMessage(Guid Id, ToastKind Kind, string Title, IReadOnlyList<string> Lines);

public sealed class ToastService
{
    private readonly List<ToastMessage> _items = [];

    public event Action? Changed;

    public IReadOnlyList<ToastMessage> Items => _items;

    public void Show(ToastKind kind, string title, IReadOnlyList<string>? lines = null, int durationMs = 4500)
    {
        var toast = new ToastMessage(Guid.NewGuid(), kind, title, lines ?? []);
        _items.Add(toast);
        Changed?.Invoke();
        _ = DismissLaterAsync(toast.Id, durationMs);
    }

    public void Dismiss(Guid id)
    {
        if (_items.RemoveAll(t => t.Id == id) > 0)
        {
            Changed?.Invoke();
        }
    }

    private async Task DismissLaterAsync(Guid id, int durationMs)
    {
        await Task.Delay(durationMs);
        Dismiss(id);
    }
}
