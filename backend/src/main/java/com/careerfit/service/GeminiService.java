package com.careerfit.service;

import com.careerfit.dto.CareerRecommendation;
import com.careerfit.dto.QuestionnaireResponse;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.stereotype.Service;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.client.RestTemplate;

import java.util.*;

@Service
public class GeminiService {
    private static final Logger logger = LoggerFactory.getLogger(GeminiService.class);
    
    @Value("${gemini.api.key}")
    private String apiKey;
    
    @Value("${gemini.api.url}")
    private String apiUrl;
    
    private final RestTemplate restTemplate;
    private final ObjectMapper objectMapper;
    
    public GeminiService() {
        this.restTemplate = new RestTemplate();
        this.objectMapper = new ObjectMapper();
    }
    
    public List<CareerRecommendation> generateCareerRecommendations(List<QuestionnaireResponse> responses) {
        try {
            String prompt = buildPrompt(responses);
            String response = callGeminiAPI(prompt);
            return parseCareerRecommendations(response);
        } catch (Exception e) {
            throw new RuntimeException("Failed to generate career recommendations: " + e.getMessage());
        }
    }
    
    private String buildPrompt(List<QuestionnaireResponse> responses) {
        StringBuilder prompt = new StringBuilder();
        prompt.append("Based on the following user questionnaire responses, recommend 5-6 career paths that best match their profile. ");
        prompt.append("For each career, provide detailed information including skills, salary range, demand score, and roadmap steps.\n\n");
        prompt.append("User Responses:\n");
        
        for (QuestionnaireResponse response : responses) {
            prompt.append("Question ").append(response.getQuestionId()).append(": ").append(response.getResponseValue()).append("\n");
        }
        
        prompt.append("\nPlease respond with a JSON array of career recommendations in the following format:\n");
        prompt.append("[\n");
        prompt.append("  {\n");
        prompt.append("    \"title\": \"Career Title\",\n");
        prompt.append("    \"description\": \"Detailed description\",\n");
        prompt.append("    \"shortDescription\": \"Brief summary\",\n");
        prompt.append("    \"requiredSkills\": [\"skill1\", \"skill2\"],\n");
        prompt.append("    \"recommendedTools\": [\"tool1\", \"tool2\"],\n");
        prompt.append("    \"averageSalaryMin\": 50000,\n");
        prompt.append("    \"averageSalaryMax\": 80000,\n");
        prompt.append("    \"demandScore\": 85,\n");
        prompt.append("    \"growthRate\": 15.5,\n");
        prompt.append("    \"experienceLevel\": \"ENTRY\",\n");
        prompt.append("    \"industry\": \"Technology\",\n");
        prompt.append("    \"workStyle\": \"REMOTE\",\n");
        prompt.append("    \"learningTimeMonths\": 12,\n");
        prompt.append("    \"matchScore\": 88,\n");
        prompt.append("    \"roadmapSteps\": [\n");
        prompt.append("      {\n");
        prompt.append("        \"level\": \"BEGINNER\",\n");
        prompt.append("        \"title\": \"Foundation Skills\",\n");
        prompt.append("        \"description\": \"Learn basic concepts\",\n");
        prompt.append("        \"estimatedDurationMonths\": 3,\n");
        prompt.append("        \"skillsToLearn\": [\"skill1\", \"skill2\"],\n");
        prompt.append("        \"learningResources\": [\"resource1\", \"resource2\"]\n");
        prompt.append("      }\n");
        prompt.append("    ]\n");
        prompt.append("  }\n");
        prompt.append("]\n");
        
        return prompt.toString();
    }
    
    private String callGeminiAPI(String prompt) {
        if (apiUrl == null || apiUrl.isBlank()) {
            throw new IllegalStateException("Gemini API URL is not configured (gemini.api.url)");
        }
        if (apiKey == null || apiKey.isBlank()) {
            throw new IllegalStateException("Gemini API key is not configured (gemini.api.key)");
        }

        try {
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            // Prefer header-based API key; do NOT include apiKey in exception messages
            headers.set("x-goog-api-key", apiKey);

            Map<String, Object> part = new HashMap<>();
            part.put("text", prompt);

            Map<String, Object> content = new HashMap<>();
            content.put("parts", Arrays.asList(part));

            Map<String, Object> requestBody = new HashMap<>();
            requestBody.put("contents", Arrays.asList(content));

            String jsonBody = objectMapper.writeValueAsString(requestBody);

            HttpEntity<String> entity = new HttpEntity<>(jsonBody, headers);

            ResponseEntity<String> response = restTemplate.exchange(
                apiUrl,
                HttpMethod.POST,
                entity,
                String.class
            );

            if (!response.getStatusCode().is2xxSuccessful()) {
                String body = response.getBody();
                int status = response.getStatusCode().value();
                logger.error("Gemini API returned non-2xx status: {} body={}", status, body);
                throw new RuntimeException("Gemini API returned status " + status);
            }

            return response.getBody();
        } catch (RuntimeException re) {
            throw re; // rethrow known runtime exceptions
        } catch (Exception e) {
            logger.error("Failed to call Gemini API: {}", e.toString());
            throw new RuntimeException("Failed to call Gemini API: " + e.getMessage());
        }
    }
    
    private List<CareerRecommendation> parseCareerRecommendations(String response) {
        try {
            JsonNode rootNode = objectMapper.readTree(response);

            // Try known structure: candidates -> [0] -> content -> parts -> [0] -> text
            JsonNode candidates = rootNode.path("candidates");
            if (candidates.isArray() && candidates.size() > 0) {
                JsonNode content = candidates.get(0).path("content");
                JsonNode parts = content.path("parts");
                if (parts.isArray() && parts.size() > 0) {
                    String text = parts.get(0).path("text").asText(null);
                    if (text != null && !text.isBlank()) {
                        return objectMapper.readValue(text,
                                objectMapper.getTypeFactory().constructCollectionType(List.class, CareerRecommendation.class));
                    }
                }
            }

            // Fallback: some responses may include an 'output' or directly the text content
            JsonNode output = rootNode.path("output");
            if (!output.isMissingNode()) {
                String possible = output.toString();
                try {
                    return objectMapper.readValue(possible,
                            objectMapper.getTypeFactory().constructCollectionType(List.class, CareerRecommendation.class));
                } catch (Exception ignore) {
                    // continue
                }
            }

            // As a last resort, try to parse the top-level body as JSON array
            if (rootNode.isArray()) {
                return objectMapper.readValue(response,
                        objectMapper.getTypeFactory().constructCollectionType(List.class, CareerRecommendation.class));
            }

            throw new RuntimeException("Invalid response format from Gemini API");
        } catch (Exception e) {
            throw new RuntimeException("Failed to parse career recommendations: " + e.getMessage());
        }
    }
}
