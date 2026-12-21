using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class UserAccount
{
    public int PersonId { get; set; }

    public string PasswordHash { get; set; } = null!;

    public string? ProfilePicture { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual Person Person { get; set; } = null!;
}
