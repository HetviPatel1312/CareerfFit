package com.careerfit.model;

import jakarta.persistence.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.annotation.LastModifiedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.time.LocalDateTime;

@Entity
@Table(name = "roadmap_skills")
@EntityListeners(AuditingEntityListener.class)
public class RoadmapSkill {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "roadmap_id", nullable = false)
    private CareerRoadmap roadmap;
    
    @Column(nullable = false)
    private String skillName;
    
    @Column(columnDefinition = "TEXT")
    private String description;
    
    @Column
    private String skillCategory; // Technical, Soft Skills, etc.
    
    @Column
    private Integer proficiencyLevel; // 1-5 scale
    
    @Column
    private Boolean isRequired = true;
    
    @Column
    private String learningPath; // How to learn this skill
    
    @CreatedDate
    @Column(nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @LastModifiedDate
    private LocalDateTime updatedAt;
    
    // Constructors
    public RoadmapSkill() {}
    
    public RoadmapSkill(CareerRoadmap roadmap, String skillName, String description) {
        this.roadmap = roadmap;
        this.skillName = skillName;
        this.description = description;
    }
    
    // Getters and Setters
    public Long getId() {
        return id;
    }
    
    public void setId(Long id) {
        this.id = id;
    }
    
    public CareerRoadmap getRoadmap() {
        return roadmap;
    }
    
    public void setRoadmap(CareerRoadmap roadmap) {
        this.roadmap = roadmap;
    }
    
    public String getSkillName() {
        return skillName;
    }
    
    public void setSkillName(String skillName) {
        this.skillName = skillName;
    }
    
    public String getDescription() {
        return description;
    }
    
    public void setDescription(String description) {
        this.description = description;
    }
    
    public String getSkillCategory() {
        return skillCategory;
    }
    
    public void setSkillCategory(String skillCategory) {
        this.skillCategory = skillCategory;
    }
    
    public Integer getProficiencyLevel() {
        return proficiencyLevel;
    }
    
    public void setProficiencyLevel(Integer proficiencyLevel) {
        this.proficiencyLevel = proficiencyLevel;
    }
    
    public Boolean getIsRequired() {
        return isRequired;
    }
    
    public void setIsRequired(Boolean isRequired) {
        this.isRequired = isRequired;
    }
    
    public String getLearningPath() {
        return learningPath;
    }
    
    public void setLearningPath(String learningPath) {
        this.learningPath = learningPath;
    }
    
    public LocalDateTime getCreatedAt() {
        return createdAt;
    }
    
    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }
    
    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }
    
    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }
}
