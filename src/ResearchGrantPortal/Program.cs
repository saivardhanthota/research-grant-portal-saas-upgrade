using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Logging;
using ResearchGrantPortal.Models;
using System;
using System.Collections.Generic;
using System.Linq;

var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

var proposals = new List<GrantProposal>
{
    new GrantProposal { ProposalId = 1, GrantCode = "NSF-2026-001", PrincipalInvestigator = "Dr. Elena Martinez", Department = "Biomedical Engineering", RequestedAmount = 450000m, Status = "Approved", ComplianceStatus = "Compliant" },
    new GrantProposal { ProposalId = 2, GrantCode = "NIH-2026-014", PrincipalInvestigator = "Dr. James Chen", Department = "Genomics & Bioinformatics", RequestedAmount = 780000m, Status = "Under Review", ComplianceStatus = "Pending" }
};

var reviews = new List<ComplianceReview>();

app.MapGet("/health", () => Results.Ok(new { status = "Healthy", version = "2.0.0", timestampUtc = DateTime.UtcNow }));

app.MapGet("/api/v2/grants", (ILogger<Program> logger) =>
{
    logger.LogInformation("GET /api/v2/grants served {Count} records.", proposals.Count);
    return Results.Ok(proposals);
});

app.MapPost("/api/v2/compliance", (ComplianceReview review, ILogger<Program> logger) =>
{
    var proposal = proposals.FirstOrDefault(p => p.ProposalId == review.ProposalId);
    if (proposal is null)
    {
        logger.LogWarning("Compliance submission failed: ProposalId {ProposalId} not found.", review.ProposalId);
        return Results.NotFound(new { error = "Grant proposal not found." });
    }

    var allowedDecisions = new[] { "Approved", "Flagged", "Rejected" };
    if (!allowedDecisions.Contains(review.Decision, StringComparer.OrdinalIgnoreCase))
    {
        logger.LogWarning("Invalid compliance decision payload: {Decision}", review.Decision);
        return Results.BadRequest(new { error = "Decision must be Approved, Flagged, or Rejected." });
    }

    review.ReviewId = reviews.Count + 1;
    review.ReviewedAt = DateTime.UtcNow;
    reviews.Add(review);

    proposal.ComplianceStatus = review.Decision.Equals("Approved", StringComparison.OrdinalIgnoreCase)
        ? "Compliant"
        : review.Decision;

    logger.LogInformation("Compliance review {ReviewId} recorded for Proposal {GrantCode} -> {Status}",
        review.ReviewId, proposal.GrantCode, proposal.ComplianceStatus);

    return Results.Created($"/api/v2/compliance/{review.ReviewId}", review);
});

app.Run();
