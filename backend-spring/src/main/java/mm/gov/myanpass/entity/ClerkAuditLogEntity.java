package mm.gov.myanpass.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "clerk_audit_logs")
public class ClerkAuditLogEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String action;

    @Column(nullable = false, length = 1000)
    private String detail;

    @Column(nullable = false)
    private String timestamp;

    public ClerkAuditLogEntity() {}

    public ClerkAuditLogEntity(String action, String detail, String timestamp) {
        this.action = action;
        this.detail = detail;
        this.timestamp = timestamp;
    }

    public Long getId() { return id; }
    public String getAction() { return action; }
    public String getDetail() { return detail; }
    public String getTimestamp() { return timestamp; }
}
