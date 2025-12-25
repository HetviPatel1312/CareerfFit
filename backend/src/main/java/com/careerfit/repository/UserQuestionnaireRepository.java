package com.careerfit.repository;

import com.careerfit.model.UserQuestionnaire;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserQuestionnaireRepository extends JpaRepository<UserQuestionnaire, Long> {
    
    List<UserQuestionnaire> findByUserId(Long userId);
    
    Optional<UserQuestionnaire> findByUserIdAndQuestionnaireId(Long userId, Long questionnaireId);
    
    List<UserQuestionnaire> findByUserIdOrderByCreatedAtDesc(Long userId);
}
