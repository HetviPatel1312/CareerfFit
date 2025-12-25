package com.careerfit.controller;

import com.careerfit.dto.AdminStatsDTO;
import com.careerfit.dto.TopCareerDTO;
import com.careerfit.dto.UserDTO;
import com.careerfit.model.Career;
import com.careerfit.model.User;
import com.careerfit.repository.CareerRepository;
import com.careerfit.repository.QuestionnaireRepository;
import com.careerfit.repository.UserCareerRepository;
import com.careerfit.repository.UserRepository;
import com.careerfit.model.UserCareer;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/admin")
@PreAuthorize("hasRole('ADMIN')")
public class AdminController {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private CareerRepository careerRepository;

    @Autowired
    private QuestionnaireRepository questionnaireRepository;

    @Autowired
    private UserCareerRepository userCareerRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    /**
     * Get dashboard statistics
     */
    @GetMapping("/stats")
    public ResponseEntity<AdminStatsDTO> getDashboardStats() {
        // Calculate date ranges
        LocalDateTime todayStart = LocalDateTime.of(LocalDate.now(), LocalTime.MIN);
        LocalDateTime weekStart = LocalDateTime.now().minusDays(7);

        // Gather statistics
        Long totalUsers = userRepository.countByRole(User.Role.USER);
        Long newUsersToday = userRepository.countByCreatedAtAfter(todayStart);
        Long newUsersThisWeek = userRepository.countByCreatedAtAfter(weekStart);
        Long assessmentsCompletedToday = questionnaireRepository.countByCreatedAtAfter(todayStart);
        Long totalCareers = careerRepository.count();
        Long roadmapsUpdated = 0L; // Placeholder - implement when roadmap tracking is added
        Long pendingApprovals = 0L; // Placeholder - implement when approval system is added

        AdminStatsDTO stats = new AdminStatsDTO(
                totalUsers,
                newUsersToday,
                newUsersThisWeek,
                assessmentsCompletedToday,
                totalCareers,
                roadmapsUpdated,
                pendingApprovals);

        return ResponseEntity.ok(stats);
    }

    @GetMapping("/users")
    public ResponseEntity<List<UserDTO>> getAllUsers() {
        List<User> users = userRepository.findAll();
        List<UserDTO> userDTOs = users.stream()
                .map(UserDTO::new)
                .collect(Collectors.toList());
        return ResponseEntity.ok(userDTOs);
    }

    @GetMapping("/users/{id}")
    public ResponseEntity<UserDTO> getUserById(@PathVariable Long id) {
        return userRepository.findById(id)
                .map(user -> ResponseEntity.ok(new UserDTO(user)))
                .orElse(ResponseEntity.notFound().build());
    }

    @PostMapping("/users")
    @Transactional
    public ResponseEntity<?> createAdmin(@RequestBody Map<String, String> payload) {
        try {
            String email = payload.get("email");
            String password = payload.get("password");
            String firstName = payload.get("firstName");
            String lastName = payload.get("lastName");

            // Validate required fields
            if (email == null || email.trim().isEmpty()) {
                return ResponseEntity.badRequest().body(Map.of("message", "Email is required"));
            }
            if (password == null || password.trim().isEmpty()) {
                return ResponseEntity.badRequest().body(Map.of("message", "Password is required"));
            }
            if (firstName == null || firstName.trim().isEmpty()) {
                return ResponseEntity.badRequest().body(Map.of("message", "First name is required"));
            }
            if (lastName == null || lastName.trim().isEmpty()) {
                return ResponseEntity.badRequest().body(Map.of("message", "Last name is required"));
            }

            // Check if email already exists
            if (userRepository.existsByEmail(email.trim())) {
                return ResponseEntity.badRequest().body(Map.of("message", "Email is already in use"));
            }

            // Create new admin user
            User user = new User();
            user.setEmail(email.trim());
            user.setPassword(passwordEncoder.encode(password));
            user.setFirstName(firstName.trim());
            user.setLastName(lastName.trim());
            // CRITICAL: Set role to ADMIN BEFORE saving
            user.setRole(User.Role.ADMIN);
            
            System.out.println("Creating admin user with email: " + email.trim() + ", role set to: " + user.getRole());

            // Save user to database
            User savedUser = userRepository.save(user);
            
            // Verify user was saved with ID
            if (savedUser.getId() == null) {
                System.err.println("ERROR: User was saved but ID is null");
                return ResponseEntity.status(500).body(Map.of("message", "Failed to save user to database"));
            }
            
            // Reload from database to ensure we have the persisted role
            User verifiedUser = userRepository.findById(savedUser.getId())
                .orElseThrow(() -> new RuntimeException("User not found after save"));
            
            // Verify role was saved correctly
            if (verifiedUser.getRole() != User.Role.ADMIN) {
                System.err.println("ERROR: User was saved but role is not ADMIN. Role: " + verifiedUser.getRole());
                return ResponseEntity.status(500).body(Map.of("message", "Failed to set ADMIN role for user. Role saved as: " + verifiedUser.getRole()));
            }
            
            System.out.println("SUCCESS: Admin user created - ID: " + verifiedUser.getId() + 
                             ", Email: " + verifiedUser.getEmail() + 
                             ", Role: " + verifiedUser.getRole());
            
            // Return UserDTO with proper JSON serialization
            UserDTO userDTO = new UserDTO(verifiedUser);
            return ResponseEntity.status(201).body(userDTO);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", "Invalid input: " + e.getMessage()));
        } catch (Exception e) {
            e.printStackTrace(); // Log the exception for debugging
            return ResponseEntity.status(500).body(Map.of("message", "Error creating admin: " + e.getMessage()));
        }
    }

    @PutMapping("/users/{id}")
    public ResponseEntity<UserDTO> updateUser(@PathVariable Long id, @RequestBody UserDTO userDTO) {
        return userRepository.findById(id)
                .map(user -> {
                    if (userDTO.getFirstName() != null) {
                        user.setFirstName(userDTO.getFirstName());
                    }
                    if (userDTO.getLastName() != null) {
                        user.setLastName(userDTO.getLastName());
                    }
                    if (userDTO.getEmail() != null) {
                        user.setEmail(userDTO.getEmail());
                    }
                    if (userDTO.getProfileImage() != null) {
                        user.setProfileImage(userDTO.getProfileImage());
                    }
                    User updatedUser = userRepository.save(user);
                    return ResponseEntity.ok(new UserDTO(updatedUser));
                })
                .orElse(ResponseEntity.notFound().build());
    }

    /**
     * Delete user
     */
    @DeleteMapping("/users/{id}")
    public ResponseEntity<Map<String, String>> deleteUser(@PathVariable Long id) {
        if (!userRepository.existsById(id)) {
            return ResponseEntity.notFound().build();
        }

        userRepository.deleteById(id);
        Map<String, String> response = new HashMap<>();
        response.put("message", "User deleted successfully");
        return ResponseEntity.ok(response);
    }

    /**
     * Get top 5 most selected careers (based on user_careers table)
     */
    @GetMapping("/analytics/top-careers")
    public ResponseEntity<List<TopCareerDTO>> getTopCareers() {
        // Count careers by how many users have them in user_careers
        Map<Career, Long> careerCounts = userCareerRepository.findAll().stream()
                .collect(Collectors.groupingBy(
                        com.careerfit.model.UserCareer::getCareer,
                        Collectors.counting()
                ));
        
        List<TopCareerDTO> topCareers = careerCounts.entrySet().stream()
                .map(entry -> new TopCareerDTO(
                        entry.getKey().getId(),
                        entry.getKey().getTitle(),
                        entry.getKey().getCategory(),
                        entry.getValue()
                ))
                .sorted((a, b) -> Long.compare(b.getSelectionCount(), a.getSelectionCount()))
                .limit(5)
                .collect(Collectors.toList());

        return ResponseEntity.ok(topCareers);
    }

    /**
     * Get user growth data for the last 7 days
     */
    @GetMapping("/analytics/user-growth")
    public ResponseEntity<List<Map<String, Object>>> getUserGrowth() {
        List<Map<String, Object>> growthData = new java.util.ArrayList<>();

        for (int i = 6; i >= 0; i--) {
            LocalDateTime dayStart = LocalDateTime.of(LocalDate.now().minusDays(i), LocalTime.MIN);
            LocalDateTime dayEnd = LocalDateTime.of(LocalDate.now().minusDays(i), LocalTime.MAX);

            long count = userRepository.findAll().stream()
                    .filter(user -> {
                        LocalDateTime createdAt = user.getCreatedAt();
                        return createdAt != null &&
                                createdAt.isAfter(dayStart) &&
                                createdAt.isBefore(dayEnd);
                    })
                    .count();

            Map<String, Object> dayData = new HashMap<>();
            dayData.put("date", LocalDate.now().minusDays(i).toString());
            dayData.put("count", count);
            growthData.add(dayData);
        }

        return ResponseEntity.ok(growthData);
    }

    /**
     * Get all careers (admin view)
     */
    @GetMapping("/careers")
    public ResponseEntity<List<Career>> getAllCareers() {
        return ResponseEntity.ok(careerRepository.findAll());
    }

    /**
     * Create new career
     */
    @PostMapping("/careers")
    public ResponseEntity<Career> createCareer(@RequestBody Career career) {
        Career savedCareer = careerRepository.save(career);
        return ResponseEntity.ok(savedCareer);
    }

    /**
     * Update career
     */
    @PutMapping("/careers/{id}")
    public ResponseEntity<Career> updateCareer(@PathVariable Long id, @RequestBody Career careerDetails) {
        return careerRepository.findById(id)
                .map(career -> {
                    if (careerDetails.getTitle() != null) {
                        career.setTitle(careerDetails.getTitle());
                    }
                    if (careerDetails.getDescription() != null) {
                        career.setDescription(careerDetails.getDescription());
                    }
                    if (careerDetails.getCategory() != null) {
                        career.setCategory(careerDetails.getCategory());
                    }
                    if (careerDetails.getAverageSalary() != null) {
                        career.setAverageSalary(careerDetails.getAverageSalary());
                    }
                    if (careerDetails.getDemandScore() != null) {
                        career.setDemandScore(careerDetails.getDemandScore());
                    }
                    if (careerDetails.getRequiredSkills() != null) {
                        career.setRequiredSkills(careerDetails.getRequiredSkills());
                    }
                    if (careerDetails.getMinimumLearningTimeMonths() != null) {
                        career.setMinimumLearningTimeMonths(careerDetails.getMinimumLearningTimeMonths());
                    }
                    Career updatedCareer = careerRepository.save(career);
                    return ResponseEntity.ok(updatedCareer);
                })
                .orElse(ResponseEntity.notFound().build());
    }

    /**
     * Delete career
     */
    @DeleteMapping("/careers/{id}")
    public ResponseEntity<Map<String, String>> deleteCareer(@PathVariable Long id) {
        if (!careerRepository.existsById(id)) {
            return ResponseEntity.notFound().build();
        }

        careerRepository.deleteById(id);
        Map<String, String> response = new HashMap<>();
        response.put("message", "Career deleted successfully");
        return ResponseEntity.ok(response);
    }
}
