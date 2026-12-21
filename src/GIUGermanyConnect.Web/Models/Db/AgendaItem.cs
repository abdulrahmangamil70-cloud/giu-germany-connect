using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class AgendaItem
{
    public int VisitId { get; set; }

    public int SeqNo { get; set; }

    public string ActivityType { get; set; } = null!;

    public string Title { get; set; } = null!;

    public DateTime DateTime { get; set; }

    public string? Location { get; set; }

    public string? Audience { get; set; }

    public virtual ProfessorVisit Visit { get; set; } = null!;
}
