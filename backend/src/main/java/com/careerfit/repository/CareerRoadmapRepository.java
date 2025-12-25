package com.careerfit.repository;

import com.careerfit.model.CareerRoadmap;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CareerRoadmapRepository extends JpaRepository<CareerRoadmap, Long> {
    
    List<CareerRoadmap> findByCareerId(Long careerId);
    
    List<CareerRoadmap> findByCareerIdOrderByStepOrder(Long careerId);

    List<CareerRoadmap> findByCareerIdAndDifficulty(Long careerId, String difficulty);
}
