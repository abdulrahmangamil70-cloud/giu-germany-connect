using System;
using System.Collections.Generic;

namespace GIUGermanyConnect.Web.Models.Db;

public partial class GeneralMoU
{
    public int AgreementId { get; set; }

    public string? Intent { get; set; }

    public string? CollabScope { get; set; }

    public string? RenewalTerms { get; set; }

    public virtual CooperationAgreement Agreement { get; set; } = null!;
}
