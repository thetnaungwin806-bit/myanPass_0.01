package mm.gov.myanpass.repository;

import mm.gov.myanpass.entity.ClerkAuditLogEntity;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ClerkAuditLogRepository extends JpaRepository<ClerkAuditLogEntity, Long> {}
