using GIUGermanyConnect.Web.Data;
using GIUGermanyConnect.Web.Models.ViewModels;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace GIUGermanyConnect.Web.Controllers;

public class UniversitiesController : AppController
{
    private readonly GiuConnectContext _db;

    private sealed record UniProfileMeta(string Highlights, string Address, double Lat, double Lng);

    private static readonly Dictionary<string, UniProfileMeta> KnownProfiles = new(StringComparer.OrdinalIgnoreCase)
    {
        ["German International University"] = new(
            "Founded in Egypt's New Administrative Capital under German academic standards, GIU operates this portal and offers Bachelor and Master degrees in Informatics & Computer Science, Engineering, Business Informatics, and Design.",
            "New Administrative Capital, Cairo Governorate, Egypt",
            30.0074, 31.7376),
        ["Ulm University"] = new(
            "Public research university in Baden-Württemberg founded in 1967, widely recognized for Computer Science, Database Systems, Engineering, and Medicine. Hosts GIU students for semester exchanges, winter schools, and joint research.",
            "Albert-Einstein-Allee 11, 89081 Ulm, Germany",
            48.4231, 9.9565),
        ["Technical University of Berlin"] = new(
            "One of Germany's largest technical universities and a member of the TU9 alliance. Located in central Berlin, it leads in Electrical Engineering, Computer Science, Innovation, and international summer/winter programs.",
            "Straße des 17. Juni 135, 10623 Berlin, Germany",
            52.5125, 13.3269),
        ["University of Stuttgart"] = new(
            "Leading TU9 research university in southwest Germany's engineering hub, renowned for Artificial Intelligence, Mechatronics, Robotics, and double-degree mobility tracks with GIU.",
            "Keplerstraße 7, 70174 Stuttgart, Germany",
            48.7813, 9.1715),
        ["Technical University of Munich"] = new(
            "Top-ranked German University of Excellence and TU9 member in Bavaria, globally recognized for Informatics, Robotics, Machine Learning, and technology entrepreneurship.",
            "Arcisstraße 21, 80333 München, Germany",
            48.1497, 11.5679),
        ["German University in Cairo"] = new(
            "Independent German-Egyptian university in New Cairo founded in cooperation with Ulm and Stuttgart universities, offering German-accredited programs in Engineering, Media Engineering, Management, and Pharmacy.",
            "Main Entrance El Tagamoa El Khames, New Cairo, Egypt",
            29.9868, 31.4397),
        ["German International University Berlin"] = new(
            "GIU's German campus in Berlin-Tegel (Am Borsigturm 162, near U6 Borsigwerke), built on the German 'Do How - Know How' applied sciences model. Offers B.Sc./M.Sc. and B.A./M.A. programs across Engineering & Technology (Media, Information, Mechatronics, Architecture), Business & Management, and Design.",
            "Am Borsigturm 162, 13507 Berlin, Germany",
            52.581847, 13.288505),
        ["Karlsruhe Institute of Technology"] = new(
            "National research center and TU9 university in Baden-Württemberg, famous for Computer Science, Energy, and Engineering research.",
            "Kaiserstraße 12, 76131 Karlsruhe, Germany",
            49.0119, 8.4170)
    };

    public UniversitiesController(GiuConnectContext db)
    {
        _db = db;
    }

    public async Task<IActionResult> Index(string? q = null)
    {
        var partners = await _db.PartnerUniversities.AsNoTracking()
            .OrderBy(u => u.Uni.Name)
            .Select(u => new
            {
                u.UniId,
                u.Uni.Name,
                u.Uni.Country,
                u.Uni.City,
                u.Uni.Description,
                u.PartnershipStatus,
                u.ContactInfo,
                Departments = u.PartnerDepartments.OrderBy(d => d.Name).Select(d => d.Name).ToList(),
                ProgramCount = u.Uni.MobilityProgramHostUnis.Count + u.Uni.ShortPrograms.Count
            })
            .ToListAsync();

        var homeDb = await _db.Gius.AsNoTracking()
            .Select(g => new
            {
                g.UniId,
                g.Uni.Name,
                g.Uni.Country,
                g.Uni.City,
                g.Uni.Description,
                ProgramCount = g.Uni.MobilityProgramSendingUnis.Count + g.Uni.ShortPrograms.Count
            })
            .FirstOrDefaultAsync();

        var vm = new UniversitiesViewModel
        {
            InitialQuery = (q ?? "").Trim(),
            Home = homeDb == null ? null : BuildItem(
                homeDb.UniId, homeDb.Name, homeDb.Country, homeDb.City, "Home University",
                "international@giu-uni.de", homeDb.Description,
                new List<string> { "Informatics & Computer Science", "Engineering", "Business Informatics & Management", "Applied Arts & Design" },
                homeDb.ProgramCount, isHome: true),
            Universities = partners.Select(p => BuildItem(
                p.UniId, p.Name, p.Country, p.City, p.PartnershipStatus,
                p.ContactInfo, p.Description, p.Departments, p.ProgramCount, isHome: false)).ToList()
        };

        return View(vm);
    }

    private static UniversityCardItem BuildItem(
        int id,
        string name,
        string country,
        string? city,
        string status,
        string? contact,
        string? dbDescription,
        List<string> departments,
        int programCount,
        bool isHome)
    {
        KnownProfiles.TryGetValue(name, out var meta);
        var desc = !string.IsNullOrWhiteSpace(dbDescription)
            ? dbDescription
            : (isHome
                ? "Home university operating the GIU Germany Connect portal."
                : $"Partner university in {(string.IsNullOrWhiteSpace(city) ? country : $"{city}, {country}")} cooperating with GIU.");
        var highlights = meta?.Highlights
            ?? $"{desc} Offers international exchange, joint supervision, and research collaboration opportunities.";
        var address = meta?.Address
            ?? (string.IsNullOrWhiteSpace(city) ? $"{name}, {country}" : $"{name}, {city}, {country}");
        var resolvedContact = string.Equals(name, "German International University Berlin", StringComparison.OrdinalIgnoreCase)
            && (string.IsNullOrWhiteSpace(contact) || contact.EndsWith(".example", StringComparison.OrdinalIgnoreCase))
            ? "Admission@giu-berlin.de · +49 (0)30 43660386-10"
            : contact;
        var resolvedDepts = departments.Count > 0
            ? departments
            : (string.Equals(name, "German International University Berlin", StringComparison.OrdinalIgnoreCase)
                ? new List<string>
                {
                    "Engineering & Technology (Media, Information, Mechatronics, Architecture)",
                    "Business & Management (Management, Finance, Accounting, Marketing)",
                    "Design (B.A. & M.A. in Design)"
                }
                : departments);

        return new UniversityCardItem(
            Id: id,
            Name: name,
            Country: country,
            City: city,
            Status: status,
            Contact: resolvedContact,
            Description: desc,
            Highlights: highlights,
            Address: address,
            Latitude: meta?.Lat,
            Longitude: meta?.Lng,
            DepartmentCount: resolvedDepts.Count,
            ProgramCount: programCount,
            Departments: resolvedDepts,
            IsHome: isHome);
    }
}
