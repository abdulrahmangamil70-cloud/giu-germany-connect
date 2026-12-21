using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class PpParticipate
{
    public int PartnerProfId { get; set; }

    public int ProjectId { get; set; }

    public string Role { get; set; } = null!;

    public virtual PartnerProfessor PartnerProf { get; set; } = null!;

    public virtual ResearchProject Project { get; set; } = null!;
}
