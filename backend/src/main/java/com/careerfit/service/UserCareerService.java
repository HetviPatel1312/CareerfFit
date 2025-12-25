package com.careerfit.service;

import com.careerfit.model.Career;
import com.careerfit.model.User;
import com.careerfit.model.UserCareer;
import com.careerfit.repository.CareerRepository;
import com.careerfit.repository.UserCareerRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class UserCareerService {
    
    @Autowired
    private UserCareerRepository userCareerRepository;
    
    @Autowired
    private CareerRepository careerRepository;
    
    public List<UserCareer> getUserCareers(User user) {
        return userCareerRepository.findByUserOrderByCreatedAtDesc(user);
    }
    
    public UserCareer addCareerToUser(User user, Long careerId, Integer matchScore) {
        Career career = careerRepository.findById(careerId)
            .orElseThrow(() -> new RuntimeException("Career not found"));
        
        Optional<UserCareer> existingUserCareer = userCareerRepository.findByUserAndCareerId(user, careerId);
        if (existingUserCareer.isPresent()) {
            return existingUserCareer.get();
        }
        
        UserCareer userCareer = new UserCareer(user, career, matchScore);
        return userCareerRepository.save(userCareer);
    }
    
    public void removeCareerFromUser(User user, Long careerId) {
        UserCareer userCareer = userCareerRepository.findByUserAndCareerId(user, careerId)
            .orElseThrow(() -> new RuntimeException("User career not found"));
        
        userCareerRepository.delete(userCareer);
    }
    
    public UserCareer updateUserCareerProgress(User user, Long careerId, Integer currentStep) {
        UserCareer userCareer = userCareerRepository.findByUserAndCareerId(user, careerId)
            .orElseThrow(() -> new RuntimeException("User career not found"));
        
        userCareer.setCurrentStep(currentStep);
        return userCareerRepository.save(userCareer);
    }
    
    public UserCareer bookmarkCareer(User user, Long careerId, Boolean isBookmarked) {
        UserCareer userCareer = userCareerRepository.findByUserAndCareerId(user, careerId)
            .orElseThrow(() -> new RuntimeException("User career not found"));
        
        userCareer.setIsBookmarked(isBookmarked);
        return userCareerRepository.save(userCareer);
    }
}

