package com.careerfit.service;

import com.careerfit.dto.CareerRecommendationResponse;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.web.reactive.function.client.WebClient;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.HashMap;
import java.util.Arrays;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.nio.file.StandardOpenOption;
import java.io.IOException;

@Service
public class AiRecommendationService {

  @Value("${gemini.api.key}")
  private String geminiApiKey;

  @Value("${gemini.api.url}")
  private String geminiApiUrl;

  private final WebClient webClient;
  private final ObjectMapper objectMapper;

  public AiRecommendationService() {
    this.webClient = WebClient.builder().build();
    this.objectMapper = new ObjectMapper();
  }

  public List<CareerRecommendationResponse> getCareerRecommendations(String questionnaireAnswers) {
    try {
      System.out.println("Generating career recommendations for answers: " + questionnaireAnswers);
      String prompt = buildPrompt(questionnaireAnswers);
      System.out.println("Built prompt for Gemini API");

      String response = callGeminiApi(prompt);
      System.out.println("Received response from Gemini API");

      // Save response to file for debugging
      saveResponseToFile(response);

      return parseGeminiResponse(response);
    } catch (Exception e) {
      System.err.println("Error in getCareerRecommendations: " + e.getMessage());
      e.printStackTrace();
      // Fallback to predefined recommendations if AI fails
      System.out.println("Falling back to hardcoded recommendations due to error");
      return getFallbackRecommendations();
    }
  }

  private String buildPrompt(String answers) {
    return String.format(
        """
            Based on the following user questionnaire answers, recommend 5-6 career paths that would be most suitable for this person.
            For each career, provide: title, description, category, average salary (USD), demand score (1-100),
            required skills (as array), learning resources (as array), roadmap steps (as array with title, description, order, difficulty),
            minimum learning time in months, and a match score (0-100) indicating how well this career fits the user.

            User Answers: %s

            Please respond with a JSON array of career objects in this exact format:
            [
              {
                "title": "Data Scientist",
                "description": "Analyzes complex data to help organizations make informed decisions",
                "category": "Technology",
                "averageSalary": 95000,
                "demandScore": 85,
                "requiredSkills": ["Python", "SQL", "Machine Learning", "Statistics"],
                "learningResources": ["Coursera Data Science Course", "Kaggle Learn", "Python for Data Science"],
                "roadmapSteps": [
                  {
                    "title": "Learn Python Basics",
                    "description": "Master Python programming fundamentals",
                    "order": 1,
                    "difficulty": "Beginner",
                    "resources": ["Python.org tutorial", "Codecademy Python"],
                    "estimatedTimeHours": 40
                  }
                ],
                "minimumLearningTimeMonths": 12,
                "matchScore": 88
              }
            ]
            """,
        answers);
  }

  private String callGeminiApi(String prompt) {
    System.out.println("Calling Gemini API URL: " + geminiApiUrl);
    // Don't log the full API key for security, but check if it's present
    if (geminiApiKey == null || geminiApiKey.isEmpty()) {
      throw new RuntimeException("Gemini API Key is missing!");
    }
    System.out.println("API Key is configured (length: " + geminiApiKey.length() + ")");

    try {
      // Build request body using ObjectMapper for proper JSON formatting
      Map<String, Object> part = new HashMap<>();
      part.put("text", prompt);

      Map<String, Object> content = new HashMap<>();
      content.put("parts", Arrays.asList(part));

      Map<String, Object> requestBody = new HashMap<>();
      requestBody.put("contents", Arrays.asList(content));

      String jsonBody = objectMapper.writeValueAsString(requestBody);

      System.out.println("Request body length: " + jsonBody.length() + " characters");
      System.out.println("--- GEMINI REQUEST BODY ---");
      System.out.println(jsonBody);
      System.out.println("---------------------------");

      return webClient.post()
          .uri(geminiApiUrl + "?key=" + geminiApiKey)
          .header(HttpHeaders.CONTENT_TYPE, MediaType.APPLICATION_JSON_VALUE)
          .bodyValue(jsonBody)
          .retrieve()
          .bodyToMono(String.class)
          .block();
    } catch (org.springframework.web.reactive.function.client.WebClientResponseException e) {
      System.err.println("Gemini API Error Status: " + e.getStatusCode());
      System.err.println("Gemini API Error Body: " + e.getResponseBodyAsString());
      throw new RuntimeException("Gemini API call failed: " + e.getMessage(), e);
    } catch (Exception e) {
      System.err.println("Failed to call Gemini API: " + e.getMessage());
      throw new RuntimeException("Gemini API call failed: " + e.getMessage(), e);
    }
  }

  private List<CareerRecommendationResponse> parseGeminiResponse(String response) {
    System.out.println("--- RAW GEMINI API RESPONSE ---");
    System.out.println(response);
    System.out.println("-------------------------------");
    try {
      JsonNode rootNode = objectMapper.readTree(response);

      // Check for error response from Gemini
      if (rootNode.has("error")) {
        System.err.println("Gemini API returned error: " + rootNode.get("error").toString());
        throw new RuntimeException("Gemini API Error: " + rootNode.get("error").toPrettyString());
      }

      JsonNode candidates = rootNode.get("candidates");
      if (candidates != null && candidates.isArray() && candidates.size() > 0) {
        JsonNode content = candidates.get(0).get("content");
        if (content != null) {
          JsonNode parts = content.get("parts");
          if (parts != null && parts.isArray() && parts.size() > 0) {
            String text = parts.get(0).get("text").asText();
            System.out.println("Extracted text from Gemini response: " + text);

            // Extract JSON from the response text
            int jsonStart = text.indexOf("[");
            int jsonEnd = text.lastIndexOf("]") + 1;
            if (jsonStart != -1 && jsonEnd != -1) {
              String jsonString = text.substring(jsonStart, jsonEnd);
              return objectMapper.readValue(jsonString,
                  objectMapper.getTypeFactory().constructCollectionType(List.class,
                      CareerRecommendationResponse.class));
            } else {
              System.err.println("Could not find JSON array [...] in response text");
            }
          }
        }
      } else {
        System.err.println("No candidates found in Gemini response");
      }
    } catch (Exception e) {
      System.err.println("Error parsing Gemini response: " + e.getMessage());
      e.printStackTrace();
    }
    throw new RuntimeException("Failed to parse valid recommendations from Gemini response");
  }

  private List<CareerRecommendationResponse> getFallbackRecommendations() {
    List<CareerRecommendationResponse> recommendations = new ArrayList<>();

    // Data Scientist
    CareerRecommendationResponse dataScientist = new CareerRecommendationResponse();
    dataScientist.setTitle("Data Scientist");
    dataScientist.setDescription(
        "Analyzes complex data to help organizations make informed decisions using statistical methods and machine learning.");
    dataScientist.setCategory("Technology");
    dataScientist.setAverageSalary(95000.0);
    dataScientist.setDemandScore(85);
    dataScientist.setRequiredSkills(List.of("Python", "SQL", "Machine Learning", "Statistics", "R"));
    dataScientist.setLearningResources(
        List.of("Coursera Data Science Course", "Kaggle Learn", "Python for Data Science"));
    dataScientist.setMinimumLearningTimeMonths(12);
    dataScientist.setMatchScore(88);
    recommendations.add(dataScientist);

    // Software Developer
    CareerRecommendationResponse softwareDev = new CareerRecommendationResponse();
    softwareDev.setTitle("Software Developer");
    softwareDev.setDescription(
        "Designs, develops, and maintains software applications using various programming languages and frameworks.");
    softwareDev.setCategory("Technology");
    softwareDev.setAverageSalary(85000.0);
    softwareDev.setDemandScore(90);
    softwareDev.setRequiredSkills(List.of("Java", "Python", "JavaScript", "Git", "Agile"));
    softwareDev.setLearningResources(List.of("FreeCodeCamp", "The Odin Project", "CS50 Harvard"));
    softwareDev.setMinimumLearningTimeMonths(8);
    softwareDev.setMatchScore(82);
    recommendations.add(softwareDev);

    // UX Designer
    CareerRecommendationResponse uxDesigner = new CareerRecommendationResponse();
    uxDesigner.setTitle("UX Designer");
    uxDesigner.setDescription(
        "Creates user-centered designs for digital products, focusing on usability and user experience.");
    uxDesigner.setCategory("Design");
    uxDesigner.setAverageSalary(75000.0);
    uxDesigner.setDemandScore(80);
    uxDesigner.setRequiredSkills(List.of("Figma", "User Research", "Prototyping", "Design Thinking"));
    uxDesigner
        .setLearningResources(List.of("Google UX Design Certificate", "Figma Academy", "Nielsen Norman Group"));
    uxDesigner.setMinimumLearningTimeMonths(6);
    uxDesigner.setMatchScore(75);
    recommendations.add(uxDesigner);

    // Digital Marketer
    CareerRecommendationResponse digitalMarketer = new CareerRecommendationResponse();
    digitalMarketer.setTitle("Digital Marketer");
    digitalMarketer.setDescription(
        "Promotes products and services through digital channels using data-driven strategies.");
    digitalMarketer.setCategory("Marketing");
    digitalMarketer.setAverageSalary(65000.0);
    digitalMarketer.setDemandScore(75);
    digitalMarketer.setRequiredSkills(List.of("Google Analytics", "Social Media", "Content Marketing", "SEO"));
    digitalMarketer.setLearningResources(
        List.of("Google Digital Marketing Course", "HubSpot Academy", "Facebook Blueprint"));
    digitalMarketer.setMinimumLearningTimeMonths(4);
    digitalMarketer.setMatchScore(70);
    recommendations.add(digitalMarketer);

    // Cloud Engineer
    CareerRecommendationResponse cloudEngineer = new CareerRecommendationResponse();
    cloudEngineer.setTitle("Cloud Engineer");
    cloudEngineer.setDescription(
        "Designs, implements, and manages cloud infrastructure and services for scalable applications.");
    cloudEngineer.setCategory("Technology");
    cloudEngineer.setAverageSalary(105000.0);
    cloudEngineer.setDemandScore(88);
    cloudEngineer.setRequiredSkills(List.of("AWS", "Docker", "Kubernetes", "Terraform", "Linux"));
    cloudEngineer.setLearningResources(List.of("AWS Training", "Docker Academy", "Kubernetes.io"));
    cloudEngineer.setMinimumLearningTimeMonths(10);
    cloudEngineer.setMatchScore(85);
    recommendations.add(cloudEngineer);

    return recommendations;
  }

  private void saveResponseToFile(String response) {
    try {
      Files.write(Paths.get("gemini_response.json"), response.getBytes(),
          StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING);
      System.out.println("Saved Gemini API response to gemini_response.json");
    } catch (IOException e) {
      System.err.println("Failed to save response to file: " + e.getMessage());
    }
  }
}
