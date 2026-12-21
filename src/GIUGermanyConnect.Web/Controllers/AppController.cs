
using GIUGermanyConnect.Web.Security;
using GIUGermanyConnect.Web.Services;
using Microsoft.AspNetCore.Mvc;

namespace GIUGermanyConnect.Web.Controllers;

/// <summary>
/// Base class for ALL our controllers (teammates: inherit from AppController, not Controller).
/// It gives one consistent way to tell the user whether an action worked (spec note a).
/// The messages are stored in TempData, which survives exactly one redirect, and are
/// displayed by Views/Shared/_Alerts.cshtml at the top of every page.
/// </summary>
public abstract class AppController : Controller
{
    /// <summary>person_id of the logged-in user (from the login cookie, never from the form).</summary>
    protected int CurrentPersonId => User.GetPersonId();

    /// <summary>Green banner.</summary>
    protected void ShowSuccess(string message) => TempData["Success"] = message;

    /// <summary>Red banner with the REASON and a "How to fix" line (steps to correct).</summary>
    protected void ShowError(string reason, string? howToFix = null)
    {
        TempData["Error"] = reason;
        TempData["Hint"] = howToFix ?? FeedbackHints.For(reason);
    }

    /// <summary>Empty text box -> null, so the procedure receives SQL NULL instead of ''.</summary>
    protected static string? Clean(string? value) => string.IsNullOrWhiteSpace(value) ? null : value.Trim();

    /// <summary>
    /// Runs a procedure and shows its message. Used when re-reading the row is not practical,
    /// so it relies on ProcResult.LooksLikeError (KEY IDEA 3 in StoredProcedureRunner).
    /// Returns true when the action worked.
    /// </summary>
    protected bool ShowProcResult(ProcResult result) => ShowProcResult(result, !result.LooksLikeError);

    /// <summary>Shortcut: show the procedure's messages as success or error.</summary>
    protected bool ShowProcResult(ProcResult result, bool success)
    {
        if (success) ShowSuccess(result.Message);
        else ShowError(result.Message.Length > 0 ? result.Message : "The action could not be completed.");
        return success;
    }
}
