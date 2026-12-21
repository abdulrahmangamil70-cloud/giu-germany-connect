using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class OppLanguageReq
{
    public int OppId { get; set; }

    public string LanguageReq { get; set; } = null!;

    public virtual Opportunity Opp { get; set; } = null!;
}
