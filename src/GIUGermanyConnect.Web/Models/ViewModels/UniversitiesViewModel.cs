namespace GIUGermanyConnect.Web.Models.ViewModels;

public record UniversityCardItem(
    int Id,
    string Name,
    string Country,
    string? City,
    string Status,
    string? Contact,
    string Description,
    string Highlights,
    string Address,
    double? Latitude,
    double? Longitude,
    int DepartmentCount,
    int ProgramCount,
    List<string> Departments,
    bool IsHome = false
)
{
    public string Slug => System.Text.RegularExpressions.Regex
        .Replace(Name.ToLowerInvariant(), "[^a-z0-9]+", "-")
        .Trim('-');

    public string LocationLabel => string.IsNullOrWhiteSpace(City) ? Country : $"{City}, {Country}";

    public string MapsQuery => Latitude.HasValue && Longitude.HasValue
        ? FormattableString.Invariant($"{Latitude.Value:0.######},{Longitude.Value:0.######}")
        : Uri.EscapeDataString(string.IsNullOrWhiteSpace(Address) ? $"{Name}, {LocationLabel}" : Address);

    public string GoogleMapsUrl => Latitude.HasValue && Longitude.HasValue
        ? FormattableString.Invariant($"https://www.google.com/maps/search/?api=1&query={Latitude.Value:0.######},{Longitude.Value:0.######}")
        : $"https://www.google.com/maps/search/?api=1&query={Uri.EscapeDataString($"{Name}, {LocationLabel}")}";

    public string EmbedMapUrl => Latitude.HasValue && Longitude.HasValue
        ? FormattableString.Invariant($"https://maps.google.com/maps?q={Latitude.Value:0.######},{Longitude.Value:0.######}&z=14&output=embed")
        : $"https://maps.google.com/maps?q={Uri.EscapeDataString($"{Name}, {LocationLabel}")}&z=13&output=embed";
}

public class UniversitiesViewModel
{
    public string InitialQuery { get; set; } = "";
    public UniversityCardItem? Home { get; set; }
    public List<UniversityCardItem> Universities { get; set; } = new();
}
