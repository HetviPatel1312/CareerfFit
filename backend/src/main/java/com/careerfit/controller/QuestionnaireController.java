package com.careerfit.controller;

import com.careerfit.dto.CareerRecommendationResponse;
import com.careerfit.dto.QuestionnaireRequest;
import com.careerfit.model.User;
import com.careerfit.service.AiRecommendationService;
import com.careerfit.service.AuthService;
import com.careerfit.service.QuestionnaireService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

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
    
    @PostMapping("/submit")
    public ResponseEntity<?> submitQuestionnaire(@Valid @RequestBody QuestionnaireRequest request) {
        try {
            User user = authService.getCurrentUser();
            questionnaireService.saveQuestionnaire(user, request);
            
            if (request.getCompletionPercentage() == 100) {
                List<CareerRecommendationResponse> recommendations = 
                    aiRecommendationService.getCareerRecommendations(request.getAnswers());
                return ResponseEntity.ok(recommendations);
            }
            
            return ResponseEntity.ok("Questionnaire saved successfully");
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Error: " + e.getMessage());
        }
    }
    
    @GetMapping("/recommendations")
    public ResponseEntity<?> getRecommendations() {
        try {
            User user = authService.getCurrentUser();
            var questionnaire = questionnaireService.getCompletedQuestionnaire(user);
            
            if (questionnaire == null) {
                return ResponseEntity.badRequest().body("No completed questionnaire found");
            }
            
            List<CareerRecommendationResponse> recommendations = 
                aiRecommendationService.getCareerRecommendations(questionnaire.getAnswers());
            
            return ResponseEntity.ok(recommendations);
        } catch (Exception e) {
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

