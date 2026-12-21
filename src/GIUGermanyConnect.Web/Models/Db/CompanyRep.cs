using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class CompanyRep
{
    public int PersonId { get; set; }

    public string CompanyName { get; set; } = null!;

    public string? Sector { get; set; }

    public string? Position { get; set; }

    public string? Location { get; set; }

    public virtual ICollection<Opportunity> Opportunities { get; set; } = new List<Opportunity>();

    public virtual Person Person { get; set; } = null!;
}
