
using System.Security.Claims;

namespace GIUGermanyConnect.Web.Security;


public static class Roles
{
    public const string SystemAdmin = "SystemAdmin";
    public const string Student = "Student";
    public const string GIUAcademic = "GIUAcademic";
    public const string CooperationCoordinator = "CooperationCoordinator";
    public const string ProgramCoordinator = "ProgramCoordinator";
    public const string PartnerProfessor = "PartnerProfessor";
    public const string CompanyRep = "CompanyRep";
    public const string TopicProvider = "TopicProvider";
    public const string Interviewer = "Interviewer";


    public static string Label(string role) => role switch
    {
        SystemAdmin => "System Admin",
        Student => "Student",
        GIUAcademic => "GIU Academic",
        CooperationCoordinator => "Cooperation Coordinator",
        ProgramCoordinator => "Program Coordinator",
        PartnerProfessor => "Partner Professor",
        CompanyRep => "Company Representative",
        TopicProvider => "Topic Provider",
        Interviewer => "Interviewer",
        _ => role
    };
}

///Custom claim names stored in the login cookie.
public static class AppClaims
{
    public const string PersonId = ClaimTypes.NameIdentifier;
    public const string InterviewerId = "interviewer_id";
    public const string ProfilePicture = "profile_picture";
}

public static class ClaimsPrincipalExtensions
{
    public static int GetPersonId(this ClaimsPrincipal user) =>
        int.Parse(user.FindFirstValue(AppClaims.PersonId)
                  ?? throw new InvalidOperationException("User is not logged in."));


    public static int? GetInterviewerId(this ClaimsPrincipal user) =>
        int.TryParse(user.FindFirstValue(AppClaims.InterviewerId), out var id) ? id : null;

    public static IEnumerable<string> GetRoles(this ClaimsPrincipal user) =>
        user.FindAll(ClaimTypes.Role).Select(c => c.Value);
}
