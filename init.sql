USE [TaskTrackerDb];
GO

IF OBJECT_ID(N'dbo.Tasks', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Tasks
    (
        Id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Tasks PRIMARY KEY,
        Title NVARCHAR(200) NOT NULL,
        Status NVARCHAR(30) NOT NULL CONSTRAINT DF_Tasks_Status DEFAULT ('Todo'),
        CreatedAt DATETIME2(7) NOT NULL CONSTRAINT DF_Tasks_CreatedAt DEFAULT (SYSUTCDATETIME())
    );
END
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_CreateTask]
    @Title NVARCHAR(200),
    @Status NVARCHAR(30) = 'Todo'
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.Tasks (Title, Status)
    OUTPUT INSERTED.Id, INSERTED.Title, INSERTED.Status, INSERTED.CreatedAt
    VALUES (@Title, @Status);
END
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_GetAllTasks]
    @Status NVARCHAR(30) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id, Title, Status, CreatedAt
    FROM dbo.Tasks
    WHERE (@Status IS NULL OR Status = @Status)
    ORDER BY Id DESC;
END
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_UpdateTaskStatus]
    @Id INT,
    @Status NVARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Tasks
    SET Status = @Status
    OUTPUT INSERTED.Id, INSERTED.Title, INSERTED.Status, INSERTED.CreatedAt
    WHERE Id = @Id;
END
GO