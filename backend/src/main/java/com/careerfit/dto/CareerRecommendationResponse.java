package com.careerfit.dto;

import java.util.List;

public class CareerRecommendationResponse {
    
    private Long careerId;
    private String title;
    private String description;
    private String category;
    private Double averageSalary;
    private String salaryCurrency;
    private Integer demandScore;
    private List<String> requiredSkills;
    private List<String> learningResources;
    private List<RoadmapStep> roadmapSteps;
    private Integer minimumLearningTimeMonths;
    private String iconUrl;
    private String imageUrl;
    private Integer matchScore;
    
    // Constructors
    public CareerRecommendationResponse() {}
    
    // Getters and Setters
    public Long getCareerId() {
        return careerId;
    }
    
    public void setCareerId(Long careerId) {
        this.careerId = careerId;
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
    
    public String getCategory() {
        return category;
    }
    
    public void setCategory(String category) {
        this.category = category;
    }
    
    public Double getAverageSalary() {
        return averageSalary;
    }
    
    public void setAverageSalary(Double averageSalary) {
        this.averageSalary = averageSalary;
    }
    
    public String getSalaryCurrency() {
        return salaryCurrency;
    }
    
    public void setSalaryCurrency(String salaryCurrency) {
        this.salaryCurrency = salaryCurrency;
    }
    
    public Integer getDemandScore() {
        return demandScore;
    }
    
    public void setDemandScore(Integer demandScore) {
        this.demandScore = demandScore;
    }
    
    public List<String> getRequiredSkills() {
        return requiredSkills;
    }
    
    public void setRequiredSkills(List<String> requiredSkills) {
        this.requiredSkills = requiredSkills;
    }
    
    public List<String> getLearningResources() {
        return learningResources;
    }
    
    public void setLearningResources(List<String> learningResources) {
        this.learningResources = learningResources;
    }
    
    public List<RoadmapStep> getRoadmapSteps() {
        return roadmapSteps;
    }
    
    public void setRoadmapSteps(List<RoadmapStep> roadmapSteps) {
        this.roadmapSteps = roadmapSteps;
    }
    
    public Integer getMinimumLearningTimeMonths() {
        return minimumLearningTimeMonths;
    }
    
    public void setMinimumLearningTimeMonths(Integer minimumLearningTimeMonths) {
        this.minimumLearningTimeMonths = minimumLearningTimeMonths;
    }
    
    public String getIconUrl() {
        return iconUrl;
    }
    
    public void setIconUrl(String iconUrl) {
        this.iconUrl = iconUrl;
    }
    
    public String getImageUrl() {
        return imageUrl;
    }
    
    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }
    
    public Integer getMatchScore() {
        return matchScore;
    }
    
    public void setMatchScore(Integer matchScore) {
        this.matchScore = matchScore;
    }
    
    public static class RoadmapStep {
        private String title;
        private String description;
        private Integer order;
        private String difficulty;
        private List<String> resources;
        private Integer estimatedTimeHours;
        
        // Constructors
        public RoadmapStep() {}
        
        public RoadmapStep(String title, String description, Integer order, String difficulty) {
            this.title = title;
            this.description = description;
            this.order = order;
            this.difficulty = difficulty;
        }
        
        // Getters and Setters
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
        
        public Integer getOrder() {
            return order;
        }
        
        public void setOrder(Integer order) {
            this.order = order;
        }
        
        public String getDifficulty() {
            return difficulty;
        }
        
        public void setDifficulty(String difficulty) {
            this.difficulty = difficulty;
        }
        
        public List<String> getResources() {
            return resources;
        }
        
        public void setResources(List<String> resources) {
            this.resources = resources;
        }
        
        public Integer getEstimatedTimeHours() {
            return estimatedTimeHours;
        }
        
        public void setEstimatedTimeHours(Integer estimatedTimeHours) {
            this.estimatedTimeHours = estimatedTimeHours;
        }
    }
}

