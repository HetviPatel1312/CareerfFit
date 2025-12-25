package com.careerfit.dto;

import jakarta.validation.constraints.NotBlank;

public class QuestionnaireRequest {
    
    @NotBlank(message = "Answers are required")
    private String answers;
    
    private Integer completionPercentage;
    
    // Constructors
    public QuestionnaireRequest() {}
    
    public QuestionnaireRequest(String answers, Integer completionPercentage) {
        this.answers = answers;
        this.completionPercentage = completionPercentage;
    }
    
    // Getters and Setters
    public String getAnswers() {
        return answers;
    }
    
    public void setAnswers(String answers) {
        this.answers = answers;
    }
    
    public Integer getCompletionPercentage() {
        return completionPercentage;
    }
    
    public void setCompletionPercentage(Integer completionPercentage) {
        this.completionPercentage = completionPercentage;
    }
}

