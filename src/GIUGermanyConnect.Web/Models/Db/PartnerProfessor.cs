using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class PartnerProfessor
{
    public int PersonId { get; set; }

    public string? Title { get; set; }

    public int PdeptId { get; set; }

    public virtual PartnerDepartment Pdept { get; set; } = null!;

    public virtual Person Person { get; set; } = null!;

    public virtual ICollection<PpParticipate> PpParticipates { get; set; } = new List<PpParticipate>();

    public virtual ICollection<ProfessorVisit> ProfessorVisits { get; set; } = new List<ProfessorVisit>();

    public virtual ICollection<ThesisTopic> ThesisTopics { get; set; } = new List<ThesisTopic>();

    public virtual ICollection<ResearchArea> Areas { get; set; } = new List<ResearchArea>();
}
