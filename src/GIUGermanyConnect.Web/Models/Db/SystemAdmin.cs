using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class SystemAdmin
{
    public int PersonId { get; set; }

    public virtual Person Person { get; set; } = null!;
}
