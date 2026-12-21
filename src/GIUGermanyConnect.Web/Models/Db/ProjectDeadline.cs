using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class ProjectDeadline
{
    public int ProjectId { get; set; }

    public DateOnly Deadline { get; set; }

    public virtual ResearchProject Project { get; set; } = null!;
}
