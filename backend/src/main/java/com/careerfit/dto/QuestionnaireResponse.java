package com.careerfit.dto;

import jakarta.validation.constraints.NotNull;

public class QuestionnaireResponse {
    
    @NotNull
    private Long questionId;
    
    @NotNull
    private String responseValue;
    
    private String responseData; // JSON string for complex responses
    
    // Constructors
    public QuestionnaireResponse() {}
    
    public QuestionnaireResponse(Long questionId, String responseValue) {
        this.questionId = questionId;
        this.responseValue = responseValue;
    }
    
    public QuestionnaireResponse(Long questionId, String responseValue, String responseData) {
        this.questionId = questionId;
        this.responseValue = responseValue;
        this.responseData = responseData;
    }
    
    // Getters and Setters
    public Long getQuestionId() {
        return questionId;
    }
    
    public void setQuestionId(Long questionId) {
        this.questionId = questionId;
    }
    
    public String getResponseValue() {
        return responseValue;
    }
    
    public void setResponseValue(String responseValue) {
        this.responseValue = responseValue;
    }
    
    public String getResponseData() {
        return responseData;
    }
    
    public void setResponseData(String responseData) {
        this.responseData = responseData;
    }
}
