
using System.Data;

namespace GIUGermanyConnect.Web.Models.ViewModels;

public record TableView(DataTable Table, string? Empty = null, string? Hide = null);
