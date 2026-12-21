
using GIUGermanyConnect.Web.Data;
using GIUGermanyConnect.Web.Security;
using GIUGermanyConnect.Web.Services;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc.Authorization;
using Microsoft.EntityFrameworkCore;

namespace GIUGermanyConnect.Web;

// WHY a class named "WebApp" instead of the usual top-level "Program":
// our database has a table called Program, so Scaffold-DbContext generates a model
// class named Program. A top-level Program.cs would ALSO create a class named
// Program, and the two names clash (compile errors in GiuConnectContext.cs).
public class WebApp
{
    public static void Main(string[] args)
    {
        var builder = WebApplication.CreateBuilder(args);

        // Used for simple reads such as filling drop-down lists. Business actions go through the stored procedures.
        builder.Services.AddDbContext<GiuConnectContext>(options =>
            options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

        // helpers. "Scoped" = one instance per web request.
        builder.Services.AddScoped<StoredProcedureRunner>();
        builder.Services.AddScoped<AuthService>();

        // Cookie authentication: after a successful login the server gives the browser an encrypted cookie that contains the user's id and roles (claims).
        builder.Services
            .AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme)
            .AddCookie(options =>
            {
                options.LoginPath = "/Account/Login";              // where [Authorize] sends anonymous users
                options.LogoutPath = "/Account/Logout";
                options.AccessDeniedPath = "/Account/AccessDenied"; // logged in, but wrong role
                options.ExpireTimeSpan = TimeSpan.FromHours(8);
                options.SlidingExpiration = true;

                // On EVERY request, re-check the account status in the database.
                //      Without this, a user that the admin Deactivates or Suspends would stay
                //      logged in until the cookie expires.
                options.Events.OnValidatePrincipal = async context =>
                {
                    var idText = context.Principal?.FindFirst(AppClaims.PersonId)?.Value;
                    var db = context.HttpContext.RequestServices.GetRequiredService<GiuConnectContext>();
                    var status = int.TryParse(idText, out var id)
                        ? await db.People.Where(p => p.PersonId == id).Select(p => p.AccountStatus).FirstOrDefaultAsync()
                        : null;
                    if (status != "Active")
                    {
                        context.RejectPrincipal();
                        await context.HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
                    }
                };
            });

        // Secure by default: EVERY page requires a logged-in user unless the action is
        //     marked [AllowAnonymous] (only Login / Register / AccessDenied are).
        //     Role checks are added per controller with [Authorize(Roles = Roles.X)].
        builder.Services.AddControllersWithViews(options =>
        {
            var loggedInOnly = new AuthorizationPolicyBuilder().RequireAuthenticatedUser().Build();
            options.Filters.Add(new AuthorizeFilter(loggedInOnly));
        });

        var app = builder.Build();

        if (!app.Environment.IsDevelopment())
        {
            app.UseExceptionHandler("/Home/Error");
            app.UseHsts();
        }

        app.UseHttpsRedirection();
        app.UseRouting();

        // (5) ORDER MATTERS: first find out WHO the user is (authentication),
        //     then decide WHAT they may open (authorization).
        app.UseAuthentication();
        app.UseAuthorization();

        app.MapStaticAssets();

        app.MapControllerRoute(
            name: "default",
            pattern: "{controller=Home}/{action=Index}/{id?}")
            .WithStaticAssets();

        app.Run();
    }
}
