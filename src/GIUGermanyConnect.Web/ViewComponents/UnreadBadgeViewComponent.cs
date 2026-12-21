//the Component 5 member.


using GIUGermanyConnect.Web.Security;
using GIUGermanyConnect.Web.Services;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;

namespace GIUGermanyConnect.Web.ViewComponents;

public class UnreadBadgeViewComponent : ViewComponent
{
    private readonly StoredProcedureRunner _sp;

    public UnreadBadgeViewComponent(StoredProcedureRunner sp) => _sp = sp;

    public async Task<IViewComponentResult> InvokeAsync()
    {
        var count = 0;
        if (UserClaimsPrincipal.Identity?.IsAuthenticated == true)
        {
            var value = await _sp.ScalarAsync("SELECT dbo.GetUnreadCount(@me)",
                new SqlParameter("@me", UserClaimsPrincipal.GetPersonId()));
            count = Convert.ToInt32(value ?? 0);
        }
        // Nothing is rendered when there are no unread notifications.
        return new Microsoft.AspNetCore.Mvc.ViewComponents.HtmlContentViewComponentResult(
            new Microsoft.AspNetCore.Html.HtmlString(
                count > 0 ? $"<span class=\"badge rounded-pill text-bg-warning nav-badge\">{count}</span>" : ""));
    }
}
