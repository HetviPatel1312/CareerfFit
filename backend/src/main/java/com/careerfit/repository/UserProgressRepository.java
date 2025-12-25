package com.careerfit.repository;

import com.careerfit.model.UserProgress;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserProgressRepository extends JpaRepository<UserProgress, Long> {
    
    List<UserProgress> findByUserId(Long userId);
    
    List<UserProgress> findByUserIdAndCurrentStatus(Long userId, String currentStatus);
    
    Optional<UserProgress> findByUserIdAndCareerId(Long userId, Long careerId);
    
    List<UserProgress> findByUserIdOrderByUpdatedAtDesc(Long userId);
}
