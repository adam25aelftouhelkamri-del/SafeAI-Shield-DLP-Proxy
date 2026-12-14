package com.example.safeaibackend.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;

import java.util.List;
import java.util.Map;

@Service
public class GeminiService {

    private final RestClient restClient;
    private final String url;

    public GeminiService(
            @Value("${gemini.api.key}") String apiKey,
            @Value("${gemini.api.url:https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent}") String baseUrl) {
        this.url = baseUrl + "?key=" + apiKey;
        this.restClient = RestClient.create();
    }

    public String consultarGemini(String mensaje) {
        Map<String, Object> body = Map.of(
                "contents", List.of(
                        Map.of("parts", List.of(Map.of("text", mensaje)
                        )
                        )
                )
        );
        return restClient.post()
                .uri(url)
                .body(body)
                .retrieve()
                .body(String.class);
    }
}
