
using System.Data;
using Microsoft.Data.SqlClient;

namespace GIUGermanyConnect.Web.Services;


/// Result of calling a Milestone 2 stored procedure.

public class ProcResult
{
    public List<string> Messages { get; } = new();

  
    public string Message
    {
        get
        {
            var text = string.Join(" ", Messages).Trim();
            return text.Length == 0 ? "" : char.ToUpper(text[0]) + text[1..];
        }
    }

   
    public bool LooksLikeError
    {
        get
        {
          
            var m = Message.Replace("''", "'").ToLowerInvariant();
            return m.Length == 0 || ErrorPattern.IsMatch(m);
        }
    }

    private static readonly System.Text.RegularExpressions.Regex ErrorPattern = new(
        @"n't|\bnot\b|\bonly\b|\bmust\b|required|\bplease\b|\bprovide\b|needs to|\bno\b|\bfull\b|invalid|" +
        @"went wrong|wrrong|database error|already|allready|should be|\bempty\b|\benter\b|couldn|" +
        @"nothing to|have to be|has passed|is cancelled",
        System.Text.RegularExpressions.RegexOptions.Compiled);
}


public class StoredProcedureRunner
{
    private readonly string _connectionString;

    public StoredProcedureRunner(IConfiguration config)
    {
        _connectionString = config.GetConnectionString("DefaultConnection")
            ?? throw new InvalidOperationException("Connection string 'DefaultConnection' is missing in appsettings.json.");
    }

   
    public async Task<ProcResult> ExecAsync(string procedureName, params SqlParameter[] parameters)
    {
        var result = new ProcResult();

        await using var connection = new SqlConnection(_connectionString);

        
        connection.InfoMessage += (_, e) =>
        {
            foreach (SqlError err in e.Errors) result.Messages.Add(err.Message);
        };

        await connection.OpenAsync();
        await using var command = new SqlCommand(procedureName, connection)
        {
           
            CommandType = CommandType.StoredProcedure
        };
        foreach (var p in parameters)
        {
            p.Value ??= DBNull.Value;          // C# null -> SQL NULL
            command.Parameters.Add(p);
        }

        try
        {
            await command.ExecuteNonQueryAsync();
        }
        catch (SqlException ex)
        {
            
            result.Messages.Add("Database error: " + ex.Message);
        }
        return result;
    }


    public async Task<DataTable> ExecQueryAsync(string procedureName, params SqlParameter[] parameters)
    {
        await using var connection = new SqlConnection(_connectionString);
        await connection.OpenAsync();
        await using var command = new SqlCommand(procedureName, connection) { CommandType = CommandType.StoredProcedure };
        foreach (var p in parameters) { p.Value ??= DBNull.Value; command.Parameters.Add(p); }

        var table = new DataTable();
        await using var reader = await command.ExecuteReaderAsync();
        table.Load(reader);
        return table;
    }


    public async Task<DataTable> QueryAsync(string sql, params SqlParameter[] parameters)
    {
        await using var connection = new SqlConnection(_connectionString);
        await connection.OpenAsync();
        await using var command = new SqlCommand(sql, connection);
        foreach (var p in parameters) { p.Value ??= DBNull.Value; command.Parameters.Add(p); }

        var table = new DataTable();
        await using var reader = await command.ExecuteReaderAsync();
        table.Load(reader);
        return table;
    }


    public async Task<object?> ScalarAsync(string sql, params SqlParameter[] parameters)
    {
        await using var connection = new SqlConnection(_connectionString);
        await connection.OpenAsync();
        await using var command = new SqlCommand(sql, connection);
        foreach (var p in parameters) { p.Value ??= DBNull.Value; command.Parameters.Add(p); }
        var value = await command.ExecuteScalarAsync();
        return value is DBNull ? null : value;
    }
}
