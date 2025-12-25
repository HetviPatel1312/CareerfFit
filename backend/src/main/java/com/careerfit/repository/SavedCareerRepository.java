package com.careerfit.repository;

import com.careerfit.model.SavedCareer;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface SavedCareerRepository extends JpaRepository<SavedCareer, Long> {
    
    List<SavedCareer> findByUserId(Long userId);
    
    List<SavedCareer> findByUserIdOrderByCreatedAtDesc(Long userId);
    
    List<SavedCareer> findByUserIdAndIsFavoriteTrue(Long userId);
    
    Optional<SavedCareer> findByUserIdAndCareerId(Long userId, Long careerId);
    
    Boolean existsByUserIdAndCareerId(Long userId, Long careerId);
}
