package com.careerfit.controller;

import com.careerfit.dto.UserCareerResponse;
import com.careerfit.model.User;
import com.careerfit.model.UserCareer;
import com.careerfit.model.Career;
import com.careerfit.service.AuthService;
import com.careerfit.service.UserCareerService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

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

            // Convert to DTOs to avoid lazy loading issues
            List<UserCareerResponse> response = userCareers.stream().map(uc -> {
                UserCareerResponse dto = new UserCareerResponse();
                dto.setId(uc.getId());
                dto.setMatchScore(uc.getMatchScore());
                dto.setCurrentStep(uc.getCurrentStep());
                dto.setIsBookmarked(uc.getIsBookmarked());
                dto.setIsCompleted(uc.getIsCompleted());
                dto.setNotes(uc.getNotes());

                // Get career details safely
                Career career = uc.getCareer();
                if (career != null) {
                    dto.setCareerId(career.getId());
                    dto.setTitle(career.getTitle());
                    dto.setCategory(career.getCategory());
                    dto.setDescription(career.getDescription());
                    dto.setAverageSalary(career.getAverageSalary());
                    dto.setDemandScore(career.getDemandScore());
                    dto.setMinimumLearningTimeMonths(career.getMinimumLearningTimeMonths());
                }

                return dto;
            }).collect(Collectors.toList());

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.badRequest().body("Error: " + e.getMessage());
        }
    }

    @GetMapping("/bookmarked")
    public ResponseEntity<?> getBookmarkedCareers() {
        try {
            User user = authService.getCurrentUser();
            List<UserCareer> userCareers = userCareerService.getUserCareers(user);

            // Filter only bookmarked careers and convert to DTOs
            List<UserCareerResponse> response = userCareers.stream()
                    .filter(uc -> uc.getIsBookmarked() != null && uc.getIsBookmarked())
                    .map(uc -> {
                        UserCareerResponse dto = new UserCareerResponse();
                        dto.setId(uc.getId());
                        dto.setMatchScore(uc.getMatchScore());
                        dto.setCurrentStep(uc.getCurrentStep());
                        dto.setIsBookmarked(uc.getIsBookmarked());
                        dto.setIsCompleted(uc.getIsCompleted());
                        dto.setNotes(uc.getNotes());

                        // Get career details safely
                        Career career = uc.getCareer();
                        if (career != null) {
                            dto.setCareerId(career.getId());
                            dto.setTitle(career.getTitle());
                            dto.setCategory(career.getCategory());
                            dto.setDescription(career.getDescription());
                            dto.setAverageSalary(career.getAverageSalary());
                            dto.setDemandScore(career.getDemandScore());
                            dto.setMinimumLearningTimeMonths(career.getMinimumLearningTimeMonths());
                        }

                        return dto;
                    }).collect(Collectors.toList());

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.badRequest().body("Error: " + e.getMessage());
        }
    }

    @PostMapping("/careers/{careerId}")
    public ResponseEntity<?> addCareerToDashboard(@PathVariable Long careerId,
            @RequestBody Map<String, Integer> request) {
        try {
            User user = authService.getCurrentUser();
            Integer matchScore = request.get("matchScore");

            if (matchScore == null) {
                matchScore = 0; // Default match score if not provided
            }

            userCareerService.addCareerToUser(user, careerId, matchScore);
            return ResponseEntity.ok(Map.of("message", "Career added successfully", "careerId", careerId));
        } catch (RuntimeException e) {
            e.printStackTrace(); // Log the error
            return ResponseEntity.badRequest().body("Error: " + e.getMessage());
        } catch (Exception e) {
            e.printStackTrace(); // Log the error
            return ResponseEntity.internalServerError().body("Internal server error: " + e.getMessage());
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
    public ResponseEntity<?> updateCareerProgress(@PathVariable Long careerId,
            @RequestBody Map<String, Integer> request) {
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
            userCareerService.bookmarkCareer(user, careerId, isBookmarked);

            String message = isBookmarked ? "Career bookmarked successfully" : "Career unbookmarked successfully";
            return ResponseEntity.ok(Map.of("message", message, "careerId", careerId, "isBookmarked", isBookmarked));
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Error: " + e.getMessage());
        }
    }
}
