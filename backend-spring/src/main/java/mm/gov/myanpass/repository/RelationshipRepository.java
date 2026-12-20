package mm.gov.myanpass.repository;

import mm.gov.myanpass.entity.RelationshipEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface RelationshipRepository extends JpaRepository<RelationshipEntity, Long> {
    List<RelationshipEntity> findBySourcePersonId(String sourcePersonId);
}
