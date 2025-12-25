package com.careerfit.controller;

import com.careerfit.dto.CareerRecommendation;
import com.careerfit.dto.QuestionnaireResponse;
import com.careerfit.model.User;
import com.careerfit.service.AuthService;
import com.careerfit.service.GeminiService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@CrossOrigin(origins = "*", maxAge = 3600)
@RestController
@RequestMapping("/api/recommendations")
public class RecommendationController {
    
    @Autowired
    private GeminiService geminiService;
    
    @Autowired
    private AuthService authService;
    
    @PostMapping("/generate")
    public ResponseEntity<?> generateRecommendations(@RequestBody List<QuestionnaireResponse> responses) {
        try {
            @SuppressWarnings("unused")
            User currentUser = authService.getCurrentUser();
            List<CareerRecommendation> recommendations = geminiService.generateCareerRecommendations(responses);
            return ResponseEntity.ok(recommendations);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Error generating recommendations: " + e.getMessage());
        }
    }
}
