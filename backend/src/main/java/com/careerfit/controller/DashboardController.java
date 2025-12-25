package com.careerfit.controller;

import com.careerfit.model.User;
import com.careerfit.model.UserCareer;
import com.careerfit.service.AuthService;
import com.careerfit.service.UserCareerService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/dashboard")
@CrossOrigin(origins = "*", maxAge = 3600)
public class DashboardController {
    
    @Autowired
    private UserCareerService userCareerService;
    
    @Autowired
    private AuthService authService;
    
    @GetMapping("/careers")
    public ResponseEntity<?> getUserCareers() {
        try {
            User user = authService.getCurrentUser();
            List<UserCareer> userCareers = userCareerService.getUserCareers(user);
            return ResponseEntity.ok(userCareers);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Error: " + e.getMessage());
        }
    }
    
    @PostMapping("/careers/{careerId}")
    public ResponseEntity<?> addCareerToDashboard(@PathVariable Long careerId, @RequestBody Map<String, Integer> request) {
        try {
            User user = authService.getCurrentUser();
            Integer matchScore = request.get("matchScore");
            UserCareer userCareer = userCareerService.addCareerToUser(user, careerId, matchScore);
            return ResponseEntity.ok(userCareer);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Error: " + e.getMessage());
        }
    }
    
    @DeleteMapping("/careers/{careerId}")
    public ResponseEntity<?> removeCareerFromDashboard(@PathVariable Long careerId) {
        try {
            User user = authService.getCurrentUser();
            userCareerService.removeCareerFromUser(user, careerId);
            return ResponseEntity.ok("Career removed from dashboard");
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Error: " + e.getMessage());
        }
    }
    
    @PutMapping("/careers/{careerId}/progress")
    public ResponseEntity<?> updateCareerProgress(@PathVariable Long careerId, @RequestBody Map<String, Integer> request) {
        try {
            User user = authService.getCurrentUser();
            Integer currentStep = request.get("currentStep");
            UserCareer userCareer = userCareerService.updateUserCareerProgress(user, careerId, currentStep);
            return ResponseEntity.ok(userCareer);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Error: " + e.getMessage());
        }
    }
    
    @PutMapping("/careers/{careerId}/bookmark")
    public ResponseEntity<?> bookmarkCareer(@PathVariable Long careerId, @RequestBody Map<String, Boolean> request) {
        try {
            User user = authService.getCurrentUser();
            Boolean isBookmarked = request.get("isBookmarked");
            UserCareer userCareer = userCareerService.bookmarkCareer(user, careerId, isBookmarked);
            return ResponseEntity.ok(userCareer);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Error: " + e.getMessage());
        }
    }
}

