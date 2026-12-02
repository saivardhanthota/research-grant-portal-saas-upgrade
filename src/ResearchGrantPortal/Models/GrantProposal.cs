using System;

namespace ResearchGrantPortal.Models
{
    public class GrantProposal
    {
        public int ProposalId { get; set; }
        public string GrantCode { get; set; } = string.Empty;
        public string PrincipalInvestigator { get; set; } = string.Empty;
        public string Department { get; set; } = string.Empty;
        public decimal RequestedAmount { get; set; }
        public DateTime SubmissionDate { get; set; } = DateTime.UtcNow;
        public string Status { get; set; } = "Submitted";
        public string ComplianceStatus { get; set; } = "Pending";
    }

    public class ComplianceReview
    {
        public int ReviewId { get; set; }
        public int ProposalId { get; set; }
        public string ReviewerEmail { get; set; } = string.Empty;
        public string Decision { get; set; } = "Pending";
        public string? Notes { get; set; }
        public DateTime ReviewedAt { get; set; } = DateTime.UtcNow;
    }
}
