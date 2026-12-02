-- =========================================================
-- BASELINE SCHEMA: v1.0 (ResearchGrantDB)
-- =========================================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'GrantProposals' AND schema_id = SCHEMA_ID('dbo'))
BEGIN
    CREATE TABLE dbo.GrantProposals (
        ProposalId INT IDENTITY(1,1) PRIMARY KEY,
        GrantCode NVARCHAR(50) NOT NULL UNIQUE,
        PrincipalInvestigator NVARCHAR(150) NOT NULL,
        Department NVARCHAR(100) NOT NULL,
        RequestedAmount DECIMAL(18,2) NOT NULL,
        SubmissionDate DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        Status NVARCHAR(50) NOT NULL DEFAULT 'Submitted'
    );
END;
GO

-- Seed Baseline Records
INSERT INTO dbo.GrantProposals (GrantCode, PrincipalInvestigator, Department, RequestedAmount, Status)
VALUES
    ('NSF-2026-001', 'Dr. Elena Martinez', 'Biomedical Engineering', 450000.00, 'Approved'),
    ('NIH-2026-014', 'Dr. James Chen', 'Genomics & Bioinformatics', 780000.00, 'Under Review'),
    ('DOE-2026-009', 'Dr. Priya Nair', 'Renewable Energy Systems', 320000.00, 'Submitted');
GO
