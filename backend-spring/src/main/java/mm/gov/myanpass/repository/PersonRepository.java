package mm.gov.myanpass.repository;

import mm.gov.myanpass.entity.PersonEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface PersonRepository extends JpaRepository<PersonEntity, String> {
    List<PersonEntity> findByHouseholdSerial(String householdSerial);
}
