using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class MobAgrSemester
{
    public int AgreementId { get; set; }

    public string Semester { get; set; } = null!;

    public virtual MobilityAgreement Agreement { get; set; } = null!;
}
