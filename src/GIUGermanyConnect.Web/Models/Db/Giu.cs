using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class Giu
{
    public int UniId { get; set; }

    public virtual University Uni { get; set; } = null!;
}
