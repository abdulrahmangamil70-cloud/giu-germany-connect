using System.Globalization;

namespace GIUGermanyConnect.Web.Services;

public static class DataFormat
{
   
    public static string Header(string column)
    {
        var text = column.Replace('_', ' ').Trim();
        return text.Length == 0 ? text : char.ToUpper(text[0]) + text[1..];
    }

    ///Turns one SQL value into display text. 
    public static string Cell(object? value) => value switch
    {
        null or DBNull => "—",  ///NULL becomes a dash.
        DateTime d when d.TimeOfDay == TimeSpan.Zero => d.ToString("yyyy-MM-dd"),
        DateTime d => d.ToString("yyyy-MM-dd HH:mm"),
        DateOnly d => d.ToString("yyyy-MM-dd"),
        TimeSpan t => t.ToString(@"hh\:mm"),
        TimeOnly t => t.ToString("HH:mm"),
        bool b => b ? "Yes" : "No",
        decimal m => m.ToString("0.##", CultureInfo.InvariantCulture),
        double f => f.ToString("0.##", CultureInfo.InvariantCulture),
        _ => value.ToString() ?? ""
    };
}
