using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class PartnerDepartment
{
    public int PdeptId { get; set; }

    public string Name { get; set; } = null!;

    public string? Description { get; set; }

    public int PartnerUniId { get; set; }

    public virtual ICollection<PartnerProfessor> PartnerProfessors { get; set; } = new List<PartnerProfessor>();

    public virtual ICollection<PartnerProgram> PartnerPrograms { get; set; } = new List<PartnerProgram>();

    public virtual PartnerUniversity PartnerUni { get; set; } = null!;
}
