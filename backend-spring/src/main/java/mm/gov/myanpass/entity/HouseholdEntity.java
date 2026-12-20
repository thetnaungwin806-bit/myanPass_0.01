package mm.gov.myanpass.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "households")
public class HouseholdEntity {
    @Id
    @Column(name = "serial_number", nullable = false, unique = true)
    private String serialNumber;

    @Column(nullable = false)
    private String township;

    @Column(nullable = false)
    private String region;

    @Column(nullable = false)
    private boolean demoFixture = true;

    public HouseholdEntity() {}

    public HouseholdEntity(String serialNumber, String township, String region) {
        this.serialNumber = serialNumber;
        this.township = township;
        this.region = region;
        this.demoFixture = true;
    }

    public String getSerialNumber() { return serialNumber; }
    public String getTownship() { return township; }
    public String getRegion() { return region; }
    public boolean isDemoFixture() { return demoFixture; }
}
