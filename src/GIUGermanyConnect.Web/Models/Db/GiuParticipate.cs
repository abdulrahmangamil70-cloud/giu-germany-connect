using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class GiuParticipate
{
    public int AcademicId { get; set; }

    public int ProjectId { get; set; }

    public string Role { get; set; } = null!;

    public virtual GiuAcademic Academic { get; set; } = null!;

    public virtual ResearchProject Project { get; set; } = null!;
}
