namespace GIUGermanyConnect.Web.Models.Db;

public partial class DoctorRating
{
    public int PersonId { get; set; }

    public string DoctorKey { get; set; } = null!;

    public int Rating { get; set; }

    public DateTime RatedAt { get; set; }
}
