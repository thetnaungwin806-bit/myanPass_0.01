package mm.gov.myanpass.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "verification_cases")
public class VerificationCaseEntity {
    @Id
    @Column(nullable = false, unique = true)
    private String caseId;

    @Column(nullable = false)
    private String applicantNameMm;

    @Column(nullable = false)
    private String applicantNameEn;

    @Column(nullable = false)
    private String documentType; // nrc | householdList | passport

    @Column(nullable = false)
    private String status; // verified | flagged | pending | submittedToOfficer

    @Column(nullable = false)
    private String nrc;

    @Column(nullable = false)
    private String householdSerial;

    @Column(nullable = false, length = 1000)
    private String aiSummary;

    @Column(length = 1000)
    private String clerkNote;

    @Column(nullable = false)
    private String submittedDate;

    public VerificationCaseEntity() {}

    public VerificationCaseEntity(
            String caseId,
            String applicantNameMm,
            String applicantNameEn,
            String documentType,
            String status,
            String nrc,
            String householdSerial,
            String aiSummary,
            String submittedDate
    ) {
        this.caseId = caseId;
        this.applicantNameMm = applicantNameMm;
        this.applicantNameEn = applicantNameEn;
        this.documentType = documentType;
        this.status = status;
        this.nrc = nrc;
        this.householdSerial = householdSerial;
        this.aiSummary = aiSummary;
        this.submittedDate = submittedDate;
    }

    public String getCaseId() { return caseId; }
    public String getApplicantNameMm() { return applicantNameMm; }
    public String getApplicantNameEn() { return applicantNameEn; }
    public String getDocumentType() { return documentType; }
    public String getStatus() { return status; }
    public String getNrc() { return nrc; }
    public String getHouseholdSerial() { return householdSerial; }
    public String getAiSummary() { return aiSummary; }
    public String getClerkNote() { return clerkNote; }
    public String getSubmittedDate() { return submittedDate; }

    public void setStatus(String status) { this.status = status; }
    public void setClerkNote(String clerkNote) { this.clerkNote = clerkNote; }
    public void setAiSummary(String aiSummary) { this.aiSummary = aiSummary; }
}
