package mm.gov.myanpass.controller;

import mm.gov.myanpass.entity.*;
import mm.gov.myanpass.repository.*;
import mm.gov.myanpass.service.AiGatewayService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.*;

@RestController
@RequestMapping("/api")
public class MyanPassController {
    private final HouseholdRepository householdRepo;
    private final PersonRepository personRepo;
    private final RelationshipRepository relRepo;
    private final VerificationCaseRepository caseRepo;
    private final ClerkAuditLogRepository auditRepo;
    private final AiGatewayService aiGateway;

    public MyanPassController(
            HouseholdRepository householdRepo,
            PersonRepository personRepo,
            RelationshipRepository relRepo,
            VerificationCaseRepository caseRepo,
            ClerkAuditLogRepository auditRepo,
            AiGatewayService aiGateway
    ) {
        this.householdRepo = householdRepo;
        this.personRepo = personRepo;
        this.relRepo = relRepo;
        this.caseRepo = caseRepo;
        this.auditRepo = auditRepo;
        this.aiGateway = aiGateway;
    }

    @GetMapping("/health")
    public Map<String, Object> health() {
        return Map.of(
                "status", "ok",
                "service", "myanpass-backend-spring",
                "aiReachable", aiGateway.isAiReachable(),
                "households", householdRepo.count(),
                "persons", personRepo.count(),
                "demoOnly", true
        );
    }

    @GetMapping("/households")
    public List<HouseholdEntity> households() {
        return householdRepo.findAll();
    }

    @GetMapping("/persons")
    public List<PersonEntity> searchPersons(@RequestParam(required = false, defaultValue = "") String q) {
        String norm = q.trim().toLowerCase();
        if (norm.isEmpty()) return personRepo.findAll();
        return personRepo.findAll().stream()
                .filter(p -> (p.getNameEn() + " " + p.getNameMm() + " " +
                        (p.getNrc() != null ? p.getNrc() : "") + " " +
                        p.getHouseholdSerial()).toLowerCase().contains(norm))
                .toList();
    }

    // ------------------------------------------------------------------
    // Progressive 4-Way Expandable Graph Endpoints
    // ------------------------------------------------------------------
    private boolean matchesDirection(String relType, String direction) {
        String r = relType.toUpperCase();
        return switch (direction.toUpperCase()) {
            case "UP" -> r.equals("FATHER") || r.equals("MOTHER") || r.equals("GRANDFATHER") || r.equals("GRANDMOTHER");
            case "DOWN" -> r.equals("SON") || r.equals("DAUGHTER");
            case "LEFT" -> r.equals("SPOUSE");
            case "RIGHT" -> r.equals("BROTHER") || r.equals("SISTER") || r.equals("SIBLING");
            default -> false;
        };
    }

    private Map<String, Object> toGraphNodeDto(PersonEntity p) {
        List<RelationshipEntity> rels = relRepo.findBySourcePersonId(p.getId());
        boolean hasUp = rels.stream().anyMatch(r -> matchesDirection(r.getRelationType(), "UP"));
        boolean hasDown = rels.stream().anyMatch(r -> matchesDirection(r.getRelationType(), "DOWN"));
        boolean hasLeft = rels.stream().anyMatch(r -> matchesDirection(r.getRelationType(), "LEFT"));
        boolean hasRight = rels.stream().anyMatch(r -> matchesDirection(r.getRelationType(), "RIGHT"));

        HouseholdEntity hh = householdRepo.findById(p.getHouseholdSerial()).orElse(null);

        Map<String, Object> dto = new LinkedHashMap<>();
        dto.put("id", p.getId());
        dto.put("nameEn", p.getNameEn());
        dto.put("nameMm", p.getNameMm());
        dto.put("gender", p.getGender());
        dto.put("nrc", p.getNrc());
        dto.put("hasNrc", p.isHasNrc());
        dto.put("dob", p.getDob());
        dto.put("profession", p.getProfession());
        dto.put("originCity", p.getOriginCity());
        dto.put("currentCity", p.getCurrentCity());
        dto.put("roleInHousehold", p.getRoleInHousehold());
        dto.put("householdSerial", p.getHouseholdSerial());
        dto.put("householdTownship", hh != null ? hh.getTownship() : "");
        dto.put("householdRegion", hh != null ? hh.getRegion() : "");
        dto.put("flagged", p.isFlagged());
        dto.put("hasUp", hasUp);
        dto.put("hasDown", hasDown);
        dto.put("hasLeft", hasLeft);
        dto.put("hasRight", hasRight);
        return dto;
    }

    @GetMapping("/graph/node/{personId}")
    public ResponseEntity<Map<String, Object>> getGraphNode(@PathVariable String personId) {
        Optional<PersonEntity> found = personRepo.findById(personId);
        if (found.isEmpty()) {
            // Also allow lookup by NRC or household serial
            found = personRepo.findAll().stream()
                    .filter(p -> (p.getNrc() != null && p.getNrc().equalsIgnoreCase(personId))
                            || p.getHouseholdSerial().equalsIgnoreCase(personId))
                    .findFirst();
        }
        return found.map(p -> ResponseEntity.ok(toGraphNodeDto(p)))
                .orElseGet(() -> ResponseEntity.notFound().build());
    }

    @GetMapping("/graph/node/{personId}/expand")
    public ResponseEntity<Map<String, Object>> expandGraph(
            @PathVariable String personId,
            @RequestParam String direction
    ) {
        if (personRepo.findById(personId).isEmpty()) {
            return ResponseEntity.notFound().build();
        }
        List<RelationshipEntity> rels = relRepo.findBySourcePersonId(personId).stream()
                .filter(r -> matchesDirection(r.getRelationType(), direction))
                .toList();

        List<Map<String, Object>> nodes = new ArrayList<>();
        List<Map<String, Object>> edges = new ArrayList<>();

        for (RelationshipEntity r : rels) {
            personRepo.findById(r.getTargetPersonId()).ifPresent(target -> {
                nodes.add(toGraphNodeDto(target));
                edges.add(Map.of(
                        "sourceId", r.getSourcePersonId(),
                        "targetId", r.getTargetPersonId(),
                        "relationType", r.getRelationType(),
                        "direction", direction.toUpperCase()
                ));
            });
        }

        return ResponseEntity.ok(Map.of(
                "sourceId", personId,
                "direction", direction.toUpperCase(),
                "nodes", nodes,
                "edges", edges
        ));
    }

    // ------------------------------------------------------------------
    // Core Record & Clerk Handoff Endpoints
    // ------------------------------------------------------------------
    @GetMapping("/cases")
    public List<Map<String, Object>> listCases() {
        List<Map<String, Object>> out = new ArrayList<>();
        for (VerificationCaseEntity c : caseRepo.findAll()) {
            out.add(toCaseDto(c));
        }
        return out;
    }

    private Map<String, Object> toCaseDto(VerificationCaseEntity c) {
        Map<String, Object> dto = new LinkedHashMap<>();
        dto.put("caseId", c.getCaseId());
        dto.put("applicantNameMm", c.getApplicantNameMm());
        dto.put("applicantNameEn", c.getApplicantNameEn());
        dto.put("documentType", c.getDocumentType());
        dto.put("status", c.getStatus());
        dto.put("submittedDate", c.getSubmittedDate());
        dto.put("aiSummary", c.getAiSummary());
        dto.put("isDemoFixture", true);
        dto.put("extractedFields", List.of(
                Map.of("label", "NRC Number", "value", c.getNrc(), "confidence", 0.96, "isMismatch", "flagged".equals(c.getStatus())),
                Map.of("label", "Household Serial", "value", c.getHouseholdSerial(), "confidence", 0.97, "isMismatch", false)
        ));
        dto.put("familyMembers", List.of());
        return dto;
    }

    @PostMapping("/records")
    public Map<String, Object> createRecord(@RequestBody Map<String, Object> body) {
        String nameMm = String.valueOf(body.getOrDefault("applicant_name_mm", ""));
        String nameEn = String.valueOf(body.getOrDefault("applicant_name_en", nameMm));
        String nrc = String.valueOf(body.getOrDefault("nrc", ""));
        String docType = String.valueOf(body.getOrDefault("document_type", "nrc"));
        String hh = String.valueOf(body.getOrDefault("household_serial", "HH-NEW"));
        String dob = String.valueOf(body.getOrDefault("dob", "1995-01-01"));
        String profession = String.valueOf(body.getOrDefault("profession", "Unspecified"));
        String city = String.valueOf(body.getOrDefault("current_city", "Yangon"));

        boolean dup = !nrc.isBlank() && personRepo.findAll().stream()
                .anyMatch(p -> p.getNrc() != null && p.getNrc().equalsIgnoreCase(nrc));

        if (!householdRepo.existsById(hh)) {
            householdRepo.save(new HouseholdEntity(hh, city, city));
        }
        String personId = "P-" + System.currentTimeMillis() % 100000;
        personRepo.save(new PersonEntity(
                personId, nameEn, nameMm, "M", nrc.isBlank() ? null : nrc, !nrc.isBlank(),
                dob, profession, city, city, "Head", hh, dup
        ));

        String caseId = "MP-DEMO-2027-" + String.format("%03d", caseRepo.count() + 1);
        VerificationCaseEntity savedCase = caseRepo.save(new VerificationCaseEntity(
                caseId, nameMm, nameEn, docType, dup ? "flagged" : "pending", nrc, hh,
                dup ? "Duplicate NRC detected against existing record." : "Saved via Spring Boot Core Gateway.",
                LocalDateTime.now().toString()
        ));

        auditRepo.save(new ClerkAuditLogEntity(
                "CREATE_RECORD",
                "Saved " + caseId + " (" + nrc + ")",
                LocalDateTime.now().toString()
        ));
        return toCaseDto(savedCase);
    }

    @PostMapping("/cases/{id}/submit-officer")
    public ResponseEntity<Map<String, Object>> submitToOfficer(
            @PathVariable String id,
            @RequestBody(required = false) Map<String, Object> body
    ) {
        Optional<VerificationCaseEntity> opt = caseRepo.findById(id);
        if (opt.isEmpty()) return ResponseEntity.notFound().build();

        VerificationCaseEntity entity = opt.get();
        String note = body != null ? String.valueOf(body.getOrDefault("note", "")) : "";
        entity.setStatus("submittedToOfficer");
        if (!note.isBlank()) {
            entity.setClerkNote(note);
            entity.setAiSummary(entity.getAiSummary() + " | Clerk note: " + note);
        }
        caseRepo.save(entity);
        auditRepo.save(new ClerkAuditLogEntity(
                "SUBMIT_OFFICER",
                "Submitted " + id + " to Approving Officer queue.",
                LocalDateTime.now().toString()
        ));
        return ResponseEntity.ok(toCaseDto(entity));
    }

    // ------------------------------------------------------------------
    // AI Gateway Proxy Endpoints -> FastAPI (:8000)
    // ------------------------------------------------------------------
    @PostMapping("/ai/nl-hierarchy")
    public Map<String, Object> nlHierarchy(@RequestBody Map<String, Object> body) {
        return aiGateway.proxyNlHierarchy(body);
    }

    @PostMapping("/ai/cross-check")
    public Map<String, Object> crossCheck(@RequestBody Map<String, Object> body) {
        return aiGateway.proxyCrossCheck(body);
    }
}
