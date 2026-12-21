// Component 5 - notifications:
//   every user: view my notifications  -> Index        (dbo.ViewMyNotifications, dbo.GetUnreadCount)
//               mark one as read       -> MarkRead     (dbo.MarkNotificationRead - checks I own it)
//               mark all as read       -> MarkAllRead  (dbo.MarkAllNotificationsRead)
//   System Admin: send a notification  -> Send         (dbo.SendNotification)
// No [Authorize(Roles)] on the class: the global filter in Program.cs already requires login,
// and every query uses CurrentPersonId, so users only ever see their own notifications.

using GIUGermanyConnect.Web.Data;
using GIUGermanyConnect.Web.Models.ViewModels;
using GIUGermanyConnect.Web.Security;
using GIUGermanyConnect.Web.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace GIUGermanyConnect.Web.Controllers;

public class NotificationsController : AppController
{
    private readonly StoredProcedureRunner _sp;
    private readonly GiuConnectContext _db;

    public NotificationsController(StoredProcedureRunner sp, GiuConnectContext db)
    {
        _sp = sp;
        _db = db;
    }

    public async Task<IActionResult> Index(bool unreadOnly = false)
    {
        var me = CurrentPersonId;
        var vm = new NotificationsViewModel
        {
            UnreadOnly = unreadOnly,
            Rows = await _sp.QueryAsync("SELECT * FROM dbo.ViewMyNotifications(@me, @unread) ORDER BY [timestamp] DESC",
                new SqlParameter("@me", me), new SqlParameter("@unread", unreadOnly)),
            UnreadCount = Convert.ToInt32(await _sp.ScalarAsync("SELECT dbo.GetUnreadCount(@me)", new SqlParameter("@me", me)) ?? 0)
        };
        return View(vm);
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> MarkRead(int notifId, bool unreadOnly = false)
    {
        ShowProcResult(await _sp.ExecAsync("dbo.MarkNotificationRead",
            new SqlParameter("@notif_id", notifId),
            new SqlParameter("@recipient_id", CurrentPersonId)));
        return RedirectToAction(nameof(Index), new { unreadOnly });
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> MarkAllRead()
    {
        ShowProcResult(await _sp.ExecAsync("dbo.MarkAllNotificationsRead",
            new SqlParameter("@recipient_id", CurrentPersonId)));
        return RedirectToAction(nameof(Index));
    }

    // ============================================================ System Admin
    [HttpGet, Authorize(Roles = Roles.SystemAdmin)]
    public async Task<IActionResult> Send(int? recipientId) => View(await Fill(new SendNotificationViewModel { RecipientId = recipientId }));

    [HttpPost, ValidateAntiForgeryToken, Authorize(Roles = Roles.SystemAdmin)]
    public async Task<IActionResult> Send(SendNotificationViewModel vm)
    {
        if (!ModelState.IsValid) return View(await Fill(vm));

        var result = await _sp.ExecAsync("dbo.SendNotification",
            new SqlParameter("@recipient_id", vm.RecipientId),
            new SqlParameter("@message", vm.Message.Trim()),
            new SqlParameter("@category", vm.Category),
            new SqlParameter("@urgency", vm.Urgency));

        if (!ShowProcResult(result)) return View(await Fill(vm));
        return RedirectToAction(nameof(Send));
    }

    private async Task<SendNotificationViewModel> Fill(SendNotificationViewModel vm)
    {
        vm.People = await _db.People.AsNoTracking().OrderBy(p => p.FullName)
            .Select(p => new SelectListItem($"{p.FullName} ({p.Email})", p.PersonId.ToString()))
            .ToListAsync();
        return vm;
    }
}
