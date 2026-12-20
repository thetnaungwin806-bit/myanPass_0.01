package mm.gov.myanpass.repository;

import mm.gov.myanpass.entity.HouseholdEntity;
import org.springframework.data.jpa.repository.JpaRepository;

public interface HouseholdRepository extends JpaRepository<HouseholdEntity, String> {}
