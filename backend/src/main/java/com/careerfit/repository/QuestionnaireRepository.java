package com.careerfit.repository;

import com.careerfit.model.Questionnaire;
import com.careerfit.model.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface QuestionnaireRepository extends JpaRepository<Questionnaire, Long> {
    
    List<Questionnaire> findByUserOrderByCreatedAtDesc(User user);
    
    Optional<Questionnaire> findByUserAndIsCompletedTrue(User user);
    
    Optional<Questionnaire> findTopByUserOrderByCreatedAtDesc(User user);
    
    long countByCreatedAtAfter(LocalDateTime date);
}

