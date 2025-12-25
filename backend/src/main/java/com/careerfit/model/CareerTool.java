package com.careerfit.model;

import jakarta.persistence.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.annotation.LastModifiedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.time.LocalDateTime;

@Entity
@Table(name = "career_tools")
@EntityListeners(AuditingEntityListener.class)
public class CareerTool {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "career_id", nullable = false)
    private Career career;
    
    @Column(nullable = false)
    private String toolName;
    
    @Column(columnDefinition = "TEXT")
    private String description;
    
    @Column
    private String category; // Software, Framework, Platform, etc.
    
    @Column
    private String difficulty; // Beginner, Intermediate, Advanced
    
    @Column
    private Boolean isEssential = false;
    
    @Column
    private String learningResources; // JSON array
    
    @CreatedDate
    @Column(nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @LastModifiedDate
    private LocalDateTime updatedAt;
    
    // Constructors
    public CareerTool() {}
    
    public CareerTool(Career career, String toolName, String description) {
        this.career = career;
        this.toolName = toolName;
        this.description = description;
    }
    
    // Getters and Setters
    public Long getId() {
        return id;
    }
    
    public void setId(Long id) {
        this.id = id;
    }
    
    public Career getCareer() {
        return career;
    }
    
    public void setCareer(Career career) {
        this.career = career;
    }
    
    public String getToolName() {
        return toolName;
    }
    
    public void setToolName(String toolName) {
        this.toolName = toolName;
    }
    
    public String getDescription() {
        return description;
    }
    
    public void setDescription(String description) {
        this.description = description;
    }
    
    public String getCategory() {
        return category;
    }
    
    public void setCategory(String category) {
        this.category = category;
    }
    
    public String getDifficulty() {
        return difficulty;
    }
    
    public void setDifficulty(String difficulty) {
        this.difficulty = difficulty;
    }
    
    public Boolean getIsEssential() {
        return isEssential;
    }
    
    public void setIsEssential(Boolean isEssential) {
        this.isEssential = isEssential;
    }
    
    public String getLearningResources() {
        return learningResources;
    }
    
    public void setLearningResources(String learningResources) {
        this.learningResources = learningResources;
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
