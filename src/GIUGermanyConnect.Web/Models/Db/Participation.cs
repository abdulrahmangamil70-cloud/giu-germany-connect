using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class Participation
{
    public int PartId { get; set; }

    public string Status { get; set; } = null!;

    public DateOnly StartDate { get; set; }

    public DateOnly EndDate { get; set; }

    public int AppId { get; set; }

    public virtual Application App { get; set; } = null!;

    public virtual Mobility? Mobility { get; set; }

    public virtual ProgramParticipation? ProgramParticipation { get; set; }
}
