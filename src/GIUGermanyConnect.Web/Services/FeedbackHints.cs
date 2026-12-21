// REASON and the STEPS needed to correct the actions


namespace GIUGermanyConnect.Web.Services;

public static class FeedbackHints
{
    public static string For(string reason)
    {
        var r = reason.ToLowerInvariant();

        // Order matters
        if (r.Contains("nothing to update"))
            return "Fill in at least one field (semester, language level or CV) before saving.";
        if (r.Contains("email") && (r.Contains("exist") || r.Contains("used")))
            return "Use a different email address. If this person is already registered, open them from the People list instead.";
        if (r.Contains("email") && (r.Contains("valid")))
            return "Type the email in the form name@domain.com.";
        if (r.Contains("student number"))
            return "Every student number must be unique. Check the student's ID card and enter the correct number.";
        if (r.Contains("semester"))
            return "Enter the current semester as a whole number between 1 and 10.";
        if (r.Contains("gpa"))
            return "Enter the GPA on the German scale: between 0.70 (best) and 5.00, or leave it empty.";
        if (r.Contains("status") && r.Contains("already"))
            return "No change was needed. Choose a different status if you want to change the account.";
        if (r.Contains("doesn't exist") || r.Contains("does not exist"))
            return "Pick the value from the drop-down list. If it is not in the list, it has to be created first.";
        if (r.Contains("required") || r.Contains("empty"))
            return "Fill in every field marked with * and submit again.";
        if (r.Contains("database error") || r.Contains("went wrong") || r.Contains("wrrong"))
            return "This is an unexpected database problem. Check your input; if it keeps happening, report the message above to the team.";

        // ---- Components 1-5 ----
        if (r.Contains("in the past") || r.Contains("past date"))
            return "Choose a date from today onwards.";
        if (r.Contains("end date") || r.Contains("closing date isn"))
            return "Fill in both dates and make the end/closing date the same as or later than the start/opening date.";
        if (r.Contains("overlapping"))
            return "Choose dates that do not overlap the existing visit (see the visits list).";
        if (r.Contains("exchange terms or double-degree"))
            return "Fill in the exchange terms, the double-degree terms, or both.";
        if (r.Contains("isn't with"))
            return "Choose an agreement signed with the partner professor's own university (the list shows the university of each agreement).";
        if (r.Contains("only be requested under an active") || r.Contains("visits can't be scheduled under"))
            return "Choose an agreement whose status is Active (the coordinator can change the status on the Agreements page).";
        if (r.Contains("activity date must fall"))
            return "Choose a date and time inside the visit period shown at the top of the page.";
        if (r.Contains("aren't open right now"))
            return "You can apply only while the opportunity is Open and today is inside its application window.";
        if (r.Contains("eligibility"))
            return "Add the missing completed courses and skills to your profile; your program must also be eligible.";
        if (r.Contains("is full") || r.Contains("are full"))
            return "No seats are left. Choose another opportunity (or, as coordinator, reject or withdraw other applications first).";
        if (r.Contains("pending application") || r.Contains("only pending"))
            return "This action is possible only while the application is still Pending.";
        if (r.Contains("accepted application"))
            return "Accept the application first, then create the participation.";
        if (r.Contains("only exist for short programs"))
            return "Thesis topics do not have participation records; nothing else is needed.";
        if (r.Contains("can't") && (r.Contains("completed") || r.Contains("cancelled")))
            return "Completed or cancelled records can no longer be changed. Choose an active one.";
        if (r.Contains("doesn't belong"))
            return "You can only act on your own records. Open the item from your own list.";
        if ((r.Contains("allready") || r.Contains("already")) && r.Contains("exists"))
            return "That name or code is already taken. Use a different one, or use the existing record from the list.";
        if (r.Contains("allready") || r.Contains("already"))
            return "This was already recorded, so nothing else is needed. Choose a different item if you meant something else.";
        if (r.Contains("must be") || r.Contains("should be") || r.Contains("needs to be"))
            return "Change the value as described above and submit again.";

        return "Correct the input mentioned above and submit the form again.";
    }
}
