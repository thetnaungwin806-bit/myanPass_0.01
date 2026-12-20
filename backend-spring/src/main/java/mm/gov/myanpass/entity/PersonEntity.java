package mm.gov.myanpass.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "persons")
public class PersonEntity {
    @Id
    @Column(nullable = false, unique = true)
    private String id;

    @Column(nullable = false)
    private String nameEn;

    @Column(nullable = false)
    private String nameMm;

    @Column(nullable = false)
    private String gender; // "M" | "F"

    private String nrc;

    @Column(nullable = false)
    private boolean hasNrc;

    @Column(nullable = false)
    private String dob;

    @Column(nullable = false)
    private String profession;

    @Column(nullable = false)
    private String originCity;

    @Column(nullable = false)
    private String currentCity;

    @Column(nullable = false)
    private String roleInHousehold; // Head, Spouse, Son, Daughter, Father, Mother, Brother, Sister

    @Column(nullable = false)
    private String householdSerial;

    @Column(nullable = false)
    private boolean flagged;

    public PersonEntity() {}

    public PersonEntity(
            String id,
            String nameEn,
            String nameMm,
            String gender,
            String nrc,
            boolean hasNrc,
            String dob,
            String profession,
            String originCity,
            String currentCity,
            String roleInHousehold,
            String householdSerial,
            boolean flagged
    ) {
        this.id = id;
        this.nameEn = nameEn;
        this.nameMm = nameMm;
        this.gender = gender;
        this.nrc = nrc;
        this.hasNrc = hasNrc;
        this.dob = dob;
        this.profession = profession;
        this.originCity = originCity;
        this.currentCity = currentCity;
        this.roleInHousehold = roleInHousehold;
        this.householdSerial = householdSerial;
        this.flagged = flagged;
    }

    public String getId() { return id; }
    public String getNameEn() { return nameEn; }
    public String getNameMm() { return nameMm; }
    public String getGender() { return gender; }
    public String getNrc() { return nrc; }
    public boolean isHasNrc() { return hasNrc; }
    public String getDob() { return dob; }
    public String getProfession() { return profession; }
    public String getOriginCity() { return originCity; }
    public String getCurrentCity() { return currentCity; }
    public String getRoleInHousehold() { return roleInHousehold; }
    public String getHouseholdSerial() { return householdSerial; }
    public boolean isFlagged() { return flagged; }
}
