using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class MobilityProgram
{
    public int OppId { get; set; }

    public string MobilityType { get; set; } = null!;

    public string? Duration { get; set; }

    public int SendingUniId { get; set; }

    public int HostUniId { get; set; }

    public virtual University HostUni { get; set; } = null!;

    public virtual Opportunity Opp { get; set; } = null!;

    public virtual University SendingUni { get; set; } = null!;
}
