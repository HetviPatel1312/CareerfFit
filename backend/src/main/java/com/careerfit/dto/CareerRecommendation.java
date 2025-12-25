package com.careerfit.dto;

import java.math.BigDecimal;
import java.util.List;

public class CareerRecommendation {
    
    private Long id;
    private String title;
    private String description;
    private String shortDescription;
    private List<String> requiredSkills;
    private List<String> recommendedTools;
    private BigDecimal averageSalaryMin;
    private BigDecimal averageSalaryMax;
    private Integer demandScore;
    private Double growthRate;
    private String experienceLevel;
    private String industry;
    private String workStyle;
    private Integer learningTimeMonths;
    private Integer matchScore; // AI-generated match score
    private List<RoadmapStep> roadmapSteps;
    
    // Constructors
    public CareerRecommendation() {}
    
    public CareerRecommendation(String title, String description, Integer matchScore) {
        this.title = title;
        this.description = description;
        this.matchScore = matchScore;
    }
    
    // Getters and Setters
    public Long getId() {
        return id;
    }
    
    public void setId(Long id) {
        this.id = id;
    }
    
    public String getTitle() {
        return title;
    }
    
    public void setTitle(String title) {
        this.title = title;
    }
    
    public String getDescription() {
        return description;
    }
    
    public void setDescription(String description) {
        this.description = description;
    }
    
    public String getShortDescription() {
        return shortDescription;
    }
    
    public void setShortDescription(String shortDescription) {
        this.shortDescription = shortDescription;
    }
    
    public List<String> getRequiredSkills() {
        return requiredSkills;
    }
    
    public void setRequiredSkills(List<String> requiredSkills) {
        this.requiredSkills = requiredSkills;
    }
    
    public List<String> getRecommendedTools() {
        return recommendedTools;
    }
    
    public void setRecommendedTools(List<String> recommendedTools) {
        this.recommendedTools = recommendedTools;
    }
    
    public BigDecimal getAverageSalaryMin() {
        return averageSalaryMin;
    }
    
    public void setAverageSalaryMin(BigDecimal averageSalaryMin) {
        this.averageSalaryMin = averageSalaryMin;
    }
    
    public BigDecimal getAverageSalaryMax() {
        return averageSalaryMax;
    }
    
    public void setAverageSalaryMax(BigDecimal averageSalaryMax) {
        this.averageSalaryMax = averageSalaryMax;
    }
    
    public Integer getDemandScore() {
        return demandScore;
    }
    
    public void setDemandScore(Integer demandScore) {
        this.demandScore = demandScore;
    }
    
    public Double getGrowthRate() {
        return growthRate;
    }
    
    public void setGrowthRate(Double growthRate) {
        this.growthRate = growthRate;
    }
    
    public String getExperienceLevel() {
        return experienceLevel;
    }
    
    public void setExperienceLevel(String experienceLevel) {
        this.experienceLevel = experienceLevel;
    }
    
    public String getIndustry() {
        return industry;
    }
    
    public void setIndustry(String industry) {
        this.industry = industry;
    }
    
    public String getWorkStyle() {
        return workStyle;
    }
    
    public void setWorkStyle(String workStyle) {
        this.workStyle = workStyle;
    }
    
    public Integer getLearningTimeMonths() {
        return learningTimeMonths;
    }
    
    public void setLearningTimeMonths(Integer learningTimeMonths) {
        this.learningTimeMonths = learningTimeMonths;
    }
    
    public Integer getMatchScore() {
        return matchScore;
    }
    
    public void setMatchScore(Integer matchScore) {
        this.matchScore = matchScore;
    }
    
    public List<RoadmapStep> getRoadmapSteps() {
        return roadmapSteps;
    }
    
    public void setRoadmapSteps(List<RoadmapStep> roadmapSteps) {
        this.roadmapSteps = roadmapSteps;
    }
    
    public static class RoadmapStep {
        private String level;
        private String title;
        private String description;
        private Integer estimatedDurationMonths;
        private List<String> skillsToLearn;
        private List<String> learningResources;
        
        // Constructors
        public RoadmapStep() {}
        
        public RoadmapStep(String level, String title, String description) {
            this.level = level;
            this.title = title;
            this.description = description;
        }
        
        // Getters and Setters
        public String getLevel() {
            return level;
        }
        
        public void setLevel(String level) {
            this.level = level;
        }
        
        public String getTitle() {
            return title;
        }
        
        public void setTitle(String title) {
            this.title = title;
        }
        
        public String getDescription() {
            return description;
        }
        
        public void setDescription(String description) {
            this.description = description;
        }
        
        public Integer getEstimatedDurationMonths() {
            return estimatedDurationMonths;
        }
        
        public void setEstimatedDurationMonths(Integer estimatedDurationMonths) {
            this.estimatedDurationMonths = estimatedDurationMonths;
        }
        
        public List<String> getSkillsToLearn() {
            return skillsToLearn;
        }
        
        public void setSkillsToLearn(List<String> skillsToLearn) {
            this.skillsToLearn = skillsToLearn;
        }
        
        public List<String> getLearningResources() {
            return learningResources;
        }
        
        public void setLearningResources(List<String> learningResources) {
            this.learningResources = learningResources;
        }
    }
}
