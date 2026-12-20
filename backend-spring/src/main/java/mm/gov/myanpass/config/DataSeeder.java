package mm.gov.myanpass.config;

import mm.gov.myanpass.entity.*;
import mm.gov.myanpass.repository.*;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
public class DataSeeder implements CommandLineRunner {
    private final HouseholdRepository householdRepo;
    private final PersonRepository personRepo;
    private final RelationshipRepository relRepo;
    private final VerificationCaseRepository caseRepo;

    public DataSeeder(
            HouseholdRepository householdRepo,
            PersonRepository personRepo,
            RelationshipRepository relRepo,
            VerificationCaseRepository caseRepo
    ) {
        this.householdRepo = householdRepo;
        this.personRepo = personRepo;
        this.relRepo = relRepo;
        this.caseRepo = caseRepo;
    }

    @Override
    public void run(String... args) {
        if (householdRepo.count() > 0) return;

        // ------------------------------------------------------------------
        // Synthetic Households (Zero Real Citizen PII)
        // ------------------------------------------------------------------
        householdRepo.saveAll(List.of(
                new HouseholdEntity("HH-101", "Tamwe", "Yangon Region"),
                new HouseholdEntity("HH-102", "Mahaaungmye", "Mandalay Region"),
                new HouseholdEntity("HH-DEMO-1001", "Zabuthiri", "Naypyitaw Union Territory"),
                new HouseholdEntity("HH-DEMO-3003", "Hlaing", "Yangon Region"),
                new HouseholdEntity("HH-DEMO-4004", "Pathein", "Ayeyarwady Region")
        ));

        // ------------------------------------------------------------------
        // Synthetic Persons
        // ------------------------------------------------------------------
        personRepo.saveAll(List.of(
                // HH-102 (Primary progressive 4-way expand demo)
                new PersonEntity("P-102-1", "U Kyaw Zin", "ဦးကျော်ဇင်", "M", "12/TaMaNa(N)142856", true, "1986-04-10", "Merchant", "Yangon", "Mandalay", "Head", "HH-102", false),
                new PersonEntity("P-102-2", "Daw Mya Mya", "ဒေါ်မြမြ", "F", "9/MaHaMa(N)084210", true, "1989-11-05", "Teacher", "Mandalay", "Mandalay", "Spouse", "HH-102", false),
                new PersonEntity("P-102-3", "Maung Min Khant", "မောင်မင်းခန့်", "M", null, false, "2018-08-14", "Student", "Mandalay", "Mandalay", "Son", "HH-102", false),
                new PersonEntity("P-102-4", "Ma Hnin Wutyi", "မနှင်းဝတ်ရည်", "F", null, false, "2015-03-27", "Student", "Mandalay", "Mandalay", "Daughter", "HH-102", false),
                // Linked parents in HH-101 (cross-frame UP expansion!)
                new PersonEntity("P-101-1", "U Aung Min", "ဦးအောင်မင်း", "M", "12/TaMaNa(N)023110", true, "1958-01-19", "Retired Engineer", "Yangon", "Yangon", "Head", "HH-101", false),
                new PersonEntity("P-101-2", "Daw Khin Lay", "ဒေါ်ခင်လေး", "F", "12/TaMaNa(N)023111", true, "1960-06-22", "Housewife", "Bago", "Yangon", "Spouse", "HH-101", false),
                new PersonEntity("P-101-3", "U Htet Aung", "ဦးထက်အောင်", "M", "12/TaMaNa(N)142900", true, "1990-02-14", "Accountant", "Yangon", "Yangon", "Brother", "HH-101", false),

                // HH-DEMO-1001 (Naypyitaw / Taunggyi + Engineer/Teacher/Housewife/Nurse)
                new PersonEntity("P-1001-1", "Maung Zaw Lin", "မောင်ဇော်လင်း", "M", "12/MRK(N)123456", true, "1994-05-18", "Electrical Engineer", "Taunggyi", "Naypyitaw", "Head", "HH-DEMO-1001", false),
                new PersonEntity("P-1001-2", "U Kyaw Myint", "ဦးကျော်မြင့်", "M", "13/TAUNGGYI(N)000101", true, "1965-03-10", "Teacher", "Kalaw", "Taunggyi", "Father", "HH-DEMO-1001", false),
                new PersonEntity("P-1001-3", "Daw Khin Aye", "ဒေါ်ခင်အေး", "F", "13/TAUNGGYI(N)000102", true, "1967-08-22", "Housewife", "Nyaungshwe", "Taunggyi", "Mother", "HH-DEMO-1001", false),
                new PersonEntity("P-1001-4", "Ma Su Myat", "မစုမြတ်", "F", "9/MAHAMA(N)000450", true, "1996-01-14", "Nurse", "Mandalay", "Naypyitaw", "Spouse", "HH-DEMO-1001", false),
                new PersonEntity("P-1001-5", "Maung Htet Aung", "မောင်ထက်အောင်", "M", null, false, "2019-04-12", "Student", "Naypyitaw", "Naypyitaw", "Son", "HH-DEMO-1001", false),

                // HH-DEMO-3003 (Duplicate NRC collision)
                new PersonEntity("P-3003-1", "Ko Thant Zin Htun", "ကိုသန့်ဇင်ထွန်း", "M", "12/HLAING(N)000319", true, "1993-09-12", "Technician", "Yangon", "Yangon", "Head", "HH-DEMO-3003", true),
                // HH-DEMO-4004 (DOB / age-gap anomaly)
                new PersonEntity("P-4004-1", "Ma Hnin Wai Lwin", "မနှင်းဝေလွင်", "F", "14/PATHEIN(N)000512", true, "1993-08-14", "Analyst", "Pathein", "Pathein", "Head", "HH-DEMO-4004", true)
        ));

        // ------------------------------------------------------------------
        // Bidirectional Kinship Relationships
        // ------------------------------------------------------------------
        relRepo.saveAll(List.of(
                // U Kyaw Zin (P-102-1) <-> Parents in HH-101
                new RelationshipEntity("P-102-1", "P-101-1", "FATHER"),
                new RelationshipEntity("P-102-1", "P-101-2", "MOTHER"),
                new RelationshipEntity("P-101-1", "P-102-1", "SON"),
                new RelationshipEntity("P-101-2", "P-102-1", "SON"),
                // U Kyaw Zin <-> Spouse Daw Mya Mya
                new RelationshipEntity("P-102-1", "P-102-2", "SPOUSE"),
                new RelationshipEntity("P-102-2", "P-102-1", "SPOUSE"),
                // U Kyaw Zin <-> Children (NO NRC minors)
                new RelationshipEntity("P-102-1", "P-102-3", "SON"),
                new RelationshipEntity("P-102-1", "P-102-4", "DAUGHTER"),
                new RelationshipEntity("P-102-3", "P-102-1", "FATHER"),
                new RelationshipEntity("P-102-4", "P-102-1", "FATHER"),
                new RelationshipEntity("P-102-2", "P-102-3", "SON"),
                new RelationshipEntity("P-102-2", "P-102-4", "DAUGHTER"),
                // U Kyaw Zin <-> Brother U Htet Aung in HH-101
                new RelationshipEntity("P-102-1", "P-101-3", "BROTHER"),
                new RelationshipEntity("P-101-3", "P-102-1", "BROTHER"),
                // Parents married couple in HH-101
                new RelationshipEntity("P-101-1", "P-101-2", "SPOUSE"),
                new RelationshipEntity("P-101-2", "P-101-1", "SPOUSE"),

                // HH-DEMO-1001
                new RelationshipEntity("P-1001-1", "P-1001-2", "FATHER"),
                new RelationshipEntity("P-1001-1", "P-1001-3", "MOTHER"),
                new RelationshipEntity("P-1001-1", "P-1001-4", "SPOUSE"),
                new RelationshipEntity("P-1001-4", "P-1001-1", "SPOUSE"),
                new RelationshipEntity("P-1001-1", "P-1001-5", "SON"),
                new RelationshipEntity("P-1001-5", "P-1001-1", "FATHER")
        ));

        // ------------------------------------------------------------------
        // Verification Cases
        // ------------------------------------------------------------------
        caseRepo.saveAll(List.of(
                new VerificationCaseEntity("MP-DEMO-2027-001", "ဦးကျော်ဇင်", "U Kyaw Zin", "householdList", "verified", "12/TaMaNa(N)142856", "HH-102", "HH-102 household verified; 2 minor children without NRC.", "2027-01-12T09:30:00"),
                new VerificationCaseEntity("MP-DEMO-2027-002", "မောင်ဇော်လင်း", "Maung Zaw Lin", "nrc", "pending", "12/MRK(N)123456", "HH-DEMO-1001", "Clean 1-degree links; awaiting officer review.", "2027-01-14T11:00:00"),
                new VerificationCaseEntity("MP-DEMO-2027-003", "ကိုသန့်ဇင်ထွန်း", "Ko Thant Zin Htun", "nrc", "flagged", "12/HLAING(N)000319", "HH-DEMO-3003", "Duplicate NRC serial 000319 detected across townships.", "2027-01-15T14:20:00"),
                new VerificationCaseEntity("MP-DEMO-2027-004", "မနှင်းဝေလွင်", "Ma Hnin Wai Lwin", "passport", "flagged", "14/PATHEIN(N)000512", "HH-DEMO-4004", "Passport DOB discrepancy & impossible age gap.", "2027-01-16T16:40:00")
        ));
    }
}
