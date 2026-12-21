using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class ProgramParticipation
{
    public int PartId { get; set; }

    public string PaymentStatus { get; set; } = null!;

    public string VisaStatus { get; set; } = null!;

    public string TravelStatus { get; set; } = null!;

    public virtual Participation Part { get; set; } = null!;
}
