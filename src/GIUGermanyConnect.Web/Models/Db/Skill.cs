using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class Skill
{
    public int SkillId { get; set; }

    public string Name { get; set; } = null!;

    public string? Category { get; set; }

    public string? Description { get; set; }

    public virtual ICollection<Opportunity> Opps { get; set; } = new List<Opportunity>();

    public virtual ICollection<Student> Students { get; set; } = new List<Student>();
}
