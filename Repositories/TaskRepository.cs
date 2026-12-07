using System.Data;
using Dapper;
using Microsoft.Data.SqlClient;
using TaskTrackerApi.Models;

namespace TaskTrackerApi.Repositories;

public class TaskRepository
{
    private readonly string _connectionString;

    public TaskRepository(IConfiguration configuration)
    {
        _connectionString = configuration.GetConnectionString("DefaultConnection")
            ?? throw new InvalidOperationException("DefaultConnection bulunamadı.");
    }

    private IDbConnection CreateConnection() => new SqlConnection(_connectionString);

    public async Task<IEnumerable<TaskItem>> GetAllAsync(string? status = null)
    {
        using var connection = CreateConnection();
        return await connection.QueryAsync<TaskItem>(
            "dbo.sp_GetAllTasks",
            new { Status = status },
            commandType: CommandType.StoredProcedure
        );
    }

    public async Task<TaskItem> CreateAsync(string title, string status = "Todo")
    {
        using var connection = CreateConnection();
        return await connection.QuerySingleAsync<TaskItem>(
            "dbo.sp_CreateTask",
            new { Title = title, Status = status },
            commandType: CommandType.StoredProcedure
        );
    }

    public async Task<TaskItem?> UpdateStatusAsync(int id, string status)
    {
        using var connection = CreateConnection();
        return await connection.QuerySingleOrDefaultAsync<TaskItem>(
            "dbo.sp_UpdateTaskStatus",
            new { Id = id, Status = status },
            commandType: CommandType.StoredProcedure
        );
    }
}