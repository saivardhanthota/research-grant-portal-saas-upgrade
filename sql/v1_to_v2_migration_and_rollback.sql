-- =========================================================
-- UPGRADE SCRIPT: v1.0 -> v2.0 (Compliance Review Workflow)
-- Target DB: ResearchGrantDB
-- =========================================================
BEGIN TRANSACTION;
BEGIN TRY
    IF COL_LENGTH('dbo.GrantProposals', 'ComplianceStatus') IS NULL
    BEGIN
        ALTER TABLE dbo.GrantProposals
        ADD ComplianceStatus NVARCHAR(50) NOT NULL
            CONSTRAINT DF_GrantProposals_ComplianceStatus DEFAULT 'Pending';
    END;

    IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'ComplianceReviews' AND schema_id = SCHEMA_ID('dbo'))
    BEGIN
        CREATE TABLE dbo.ComplianceReviews (
            ReviewId INT IDENTITY(1,1) PRIMARY KEY,
            ProposalId INT NOT NULL
                CONSTRAINT FK_ComplianceReviews_GrantProposals
                FOREIGN KEY REFERENCES dbo.GrantProposals(ProposalId),
            ReviewerEmail NVARCHAR(255) NOT NULL,
            Decision NVARCHAR(50) NOT NULL CHECK (Decision IN ('Approved', 'Flagged', 'Rejected')),
            Notes NVARCHAR(1000) NULL,
            ReviewedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
        );
    END;

    UPDATE dbo.GrantProposals
    SET ComplianceStatus = 'Compliant'
    WHERE Status = 'Approved' AND ComplianceStatus = 'Pending';

    COMMIT TRANSACTION;
    PRINT 'Upgrade to v2.0 completed successfully.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
    RAISERROR('v2.0 Upgrade failed and was rolled back: %s', 16, 1, @ErrMsg);
END CATCH;
GO

SELECT
    Status,
    ComplianceStatus,
    COUNT(*) AS ProposalCount,
    SUM(RequestedAmount) AS TotalFunding
FROM dbo.GrantProposals
GROUP BY Status, ComplianceStatus;
GO

-- =========================================================
-- ROLLBACK SCRIPT: v2.0 -> v1.0 (Execute ONLY if UAT fails)
-- =========================================================
/*
BEGIN TRANSACTION;
BEGIN TRY
    DROP TABLE IF EXISTS dbo.ComplianceReviews;

    IF COL_LENGTH('dbo.GrantProposals', 'ComplianceStatus') IS NOT NULL
    BEGIN
        ALTER TABLE dbo.GrantProposals DROP CONSTRAINT DF_GrantProposals_ComplianceStatus;
        ALTER TABLE dbo.GrantProposals DROP COLUMN ComplianceStatus;
    END;

    COMMIT TRANSACTION;
    PRINT 'Rollback to v1.0 completed successfully.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
*/
