package mm.gov.myanpass.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;

import java.time.Duration;
import java.util.List;
import java.util.Map;

@Service
public class AiGatewayService {
    private final String aiBaseUrl;
    private final RestClient fastApiClient;
    private final RestClient healthClient;

    public AiGatewayService(
            @Value("${myanpass.ai.base-url:http://127.0.0.1:8000}") String aiBaseUrl,
            @Value("${myanpass.ai.timeout-seconds:60}") int timeoutSeconds
    ) {
        this.aiBaseUrl = aiBaseUrl;

        SimpleClientHttpRequestFactory aiFactory = new SimpleClientHttpRequestFactory();
        aiFactory.setConnectTimeout(Duration.ofSeconds(3));
        aiFactory.setReadTimeout(Duration.ofSeconds(timeoutSeconds));
        this.fastApiClient = RestClient.builder()
                .baseUrl(aiBaseUrl)
                .requestFactory(aiFactory)
                .build();

        SimpleClientHttpRequestFactory healthFactory = new SimpleClientHttpRequestFactory();
        healthFactory.setConnectTimeout(Duration.ofMillis(1200));
        healthFactory.setReadTimeout(Duration.ofMillis(1200));
        this.healthClient = RestClient.builder()
                .baseUrl(aiBaseUrl)
                .requestFactory(healthFactory)
                .build();
    }

    public boolean isAiReachable() {
        try {
            Map<?, ?> resp = healthClient.get()
                    .uri("/health")
                    .retrieve()
                    .body(Map.class);
            return resp != null && "ok".equals(resp.get("status"));
        } catch (Exception ex) {
            return false;
        }
    }

    @SuppressWarnings("unchecked")
    public Map<String, Object> proxyNlHierarchy(Map<String, Object> body) {
        try {
            Map<String, Object> resp = fastApiClient.post()
                    .uri("/api/ai/nl-hierarchy")
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(body)
                    .retrieve()
                    .body(Map.class);
            if (resp != null) return resp;
        } catch (Exception ignored) {
        }
        return Map.of(
                "found", false,
                "dimension", "family",
                "degree", 1,
                "title", "AI Service Unavailable",
                "summary", "FastAPI (" + aiBaseUrl + ") is offline; using local fallback.",
                "nodes", List.of(),
                "edges", List.of()
        );
    }

    @SuppressWarnings("unchecked")
    public Map<String, Object> proxyCrossCheck(Map<String, Object> body) {
        try {
            Map<String, Object> resp = fastApiClient.post()
                    .uri("/api/ai/cross-check")
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(body)
                    .retrieve()
                    .body(Map.class);
            if (resp != null) return resp;
        } catch (Exception ignored) {
        }
        return Map.of(
                "found", true,
                "degree", body.getOrDefault("degree", 1),
                "checked_persons", 0,
                "flags", List.of(),
                "summary", "FastAPI (" + aiBaseUrl + ") is offline; degraded local fallback."
        );
    }
}
