package com.careerfit.controller;

import com.careerfit.dto.CareerRecommendationResponse;
import com.careerfit.dto.QuestionnaireRequest;
import com.careerfit.model.User;
import com.careerfit.model.UserCareer;
import com.careerfit.model.Career;
import com.careerfit.service.AiRecommendationService;
import com.careerfit.service.AuthService;
import com.careerfit.service.QuestionnaireService;
import com.careerfit.service.UserCareerService;
import com.fasterxml.jackson.core.type.TypeReference;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/questionnaire")
@CrossOrigin(origins = "*", maxAge = 3600)
public class QuestionnaireController {

    @Autowired
    private QuestionnaireService questionnaireService;

    @Autowired
    private AiRecommendationService aiRecommendationService;

    @Autowired
    private AuthService authService;

    @Autowired
    private UserCareerService userCareerService;

    @Autowired
    private com.careerfit.repository.CareerRepository careerRepository;

    @Autowired
    private com.fasterxml.jackson.databind.ObjectMapper objectMapper;

    @PostMapping("/submit")
    public ResponseEntity<?> submitQuestionnaire(@Valid @RequestBody QuestionnaireRequest request,
            org.springframework.validation.BindingResult bindingResult) {
        if (bindingResult.hasErrors()) {
            System.out.println("Validation errors: " + bindingResult.getAllErrors());
            return ResponseEntity.badRequest().body(bindingResult.getAllErrors());
        }
        try {
            System.out.println("Received questionnaire submission: " + request.getAnswers());
            User user = authService.getCurrentUser();
            System.out.println("Processing questionnaire for user: " + user.getEmail());
            questionnaireService.saveQuestionnaire(user, request);

            if (request.getCompletionPercentage() == 100) {
                // Generate recommendations from AI
                List<CareerRecommendationResponse> recommendations = aiRecommendationService
                        .getCareerRecommendations(request.getAnswers());

                // Save recommendations to database and link to user
                for (CareerRecommendationResponse rec : recommendations) {
                    // Check if career exists (using findFirstByTitle to handle potential duplicates
                    // safely)
                    Career career = careerRepository.findFirstByTitle(rec.getTitle())
                            .orElseGet(() -> {
                                Career newCareer = new Career();
                                newCareer.setTitle(rec.getTitle());
                                newCareer.setDescription(rec.getDescription());
                                newCareer.setCategory(rec.getCategory());
                                newCareer.setAverageSalary(rec.getAverageSalary());
                                newCareer.setDemandScore(rec.getDemandScore());
                                newCareer.setMinimumLearningTimeMonths(rec.getMinimumLearningTimeMonths());

                                try {
                                    newCareer.setRequiredSkills(
                                            objectMapper.writeValueAsString(rec.getRequiredSkills()));
                                    newCareer.setLearningResources(
                                            objectMapper.writeValueAsString(rec.getLearningResources()));
                                    newCareer.setRoadmapSteps(objectMapper.writeValueAsString(rec.getRoadmapSteps()));
                                } catch (Exception e) {
                                    e.printStackTrace();
                                }

                                return careerRepository.save(newCareer);
                            });

                    // Set the ID back to the response object so the frontend can use it
                    rec.setCareerId(career.getId());

                    // Add to user dashboard (unique to user)
                    userCareerService.addCareerToUser(user, career.getId(), rec.getMatchScore());
                }

                return ResponseEntity.ok(recommendations);
            }

            return ResponseEntity.ok("Questionnaire saved successfully");
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.badRequest().body("Error: " + e.getMessage());
        }
    }

    @GetMapping("/recommendations")
    public ResponseEntity<?> getRecommendations() {
        try {
            User user = authService.getCurrentUser();

            // 1. Try to fetch existing career recommendations from the database for this
            // user
            List<UserCareer> userCareers = userCareerService.getUserCareers(user);

            if (userCareers != null && !userCareers.isEmpty()) {
                // Map UserCareer entities to CareerRecommendationResponse DTOs
                List<CareerRecommendationResponse> responses = userCareers.stream().map(uc -> {
                    Career c = uc.getCareer();
                    CareerRecommendationResponse res = new CareerRecommendationResponse();
                    res.setCareerId(c.getId());
                    res.setTitle(c.getTitle());
                    res.setDescription(c.getDescription());
                    res.setCategory(c.getCategory());
                    res.setAverageSalary(c.getAverageSalary());
                    res.setSalaryCurrency(c.getSalaryCurrency());
                    res.setDemandScore(c.getDemandScore());
                    res.setMinimumLearningTimeMonths(c.getMinimumLearningTimeMonths());
                    res.setIconUrl(c.getIconUrl());
                    res.setImageUrl(c.getImageUrl());
                    res.setMatchScore(uc.getMatchScore()); // Use the stored match score specifically for this user

                    // Deserialize JSON strings back to Lists
                    try {
                        if (c.getRequiredSkills() != null) {
                            res.setRequiredSkills(
                                    objectMapper.readValue(c.getRequiredSkills(), new TypeReference<List<String>>() {
                                    }));
                        }
                        if (c.getLearningResources() != null) {
                            res.setLearningResources(
                                    objectMapper.readValue(c.getLearningResources(), new TypeReference<List<String>>() {
                                    }));
                        }
                        if (c.getRoadmapSteps() != null) {
                            res.setRoadmapSteps(objectMapper.readValue(c.getRoadmapSteps(),
                                    new TypeReference<List<CareerRecommendationResponse.RoadmapStep>>() {
                                    }));
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                    return res;
                }).collect(Collectors.toList());

                return ResponseEntity.ok(responses);
            }

            // 2. If no existing careers found, fall back to AI generation (only if
            // questionnaire exists)
            var questionnaire = questionnaireService.getCompletedQuestionnaire(user);

            if (questionnaire == null) {
                return ResponseEntity.badRequest().body("No completed questionnaire found");
            }

            List<CareerRecommendationResponse> recommendations = aiRecommendationService
                    .getCareerRecommendations(questionnaire.getAnswers());

            // Note: Ideally we should save these generated ones too, but the main entry
            // point for saving is /submit.
            // If we are here, it means /submit failed to save user_careers or hasn't been
            // called properly.
            // For now, returning the AI response is a safe fallback.

            return ResponseEntity.ok(recommendations);
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.badRequest().body("Error: " + e.getMessage());
        }
    }

    @GetMapping("/history")
    public ResponseEntity<?> getQuestionnaireHistory() {
        try {
            User user = authService.getCurrentUser();
            return ResponseEntity.ok(questionnaireService.getUserQuestionnaires(user));
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Error: " + e.getMessage());
        }
    }
}
