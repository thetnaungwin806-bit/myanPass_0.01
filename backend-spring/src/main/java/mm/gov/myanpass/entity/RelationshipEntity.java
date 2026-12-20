package mm.gov.myanpass.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "relationships")
public class RelationshipEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String sourcePersonId;

    @Column(nullable = false)
    private String targetPersonId;

    @Column(nullable = false)
    private String relationType; // FATHER, MOTHER, SPOUSE, SON, DAUGHTER, BROTHER, SISTER, GRANDFATHER

    public RelationshipEntity() {}

    public RelationshipEntity(String sourcePersonId, String targetPersonId, String relationType) {
        this.sourcePersonId = sourcePersonId;
        this.targetPersonId = targetPersonId;
        this.relationType = relationType;
    }

    public Long getId() { return id; }
    public String getSourcePersonId() { return sourcePersonId; }
    public String getTargetPersonId() { return targetPersonId; }
    public String getRelationType() { return relationType; }
}
