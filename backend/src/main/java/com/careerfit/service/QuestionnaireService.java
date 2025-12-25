package com.careerfit.service;

import com.careerfit.dto.QuestionnaireRequest;
import com.careerfit.model.Questionnaire;
import com.careerfit.model.User;
import com.careerfit.repository.QuestionnaireRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class QuestionnaireService {
    
    @Autowired
    private QuestionnaireRepository questionnaireRepository;
    
    public Questionnaire saveQuestionnaire(User user, QuestionnaireRequest request) {
        Questionnaire questionnaire = new Questionnaire();
        questionnaire.setUser(user);
        questionnaire.setAnswers(request.getAnswers());
        questionnaire.setCompletionPercentage(request.getCompletionPercentage());
        questionnaire.setIsCompleted(request.getCompletionPercentage() == 100);
        
        return questionnaireRepository.save(questionnaire);
    }
    
    public List<Questionnaire> getUserQuestionnaires(User user) {
        return questionnaireRepository.findByUserOrderByCreatedAtDesc(user);
    }
    
    public Questionnaire getLatestQuestionnaire(User user) {
        return questionnaireRepository.findTopByUserOrderByCreatedAtDesc(user).orElse(null);
    }
    
    public Questionnaire getCompletedQuestionnaire(User user) {
        return questionnaireRepository.findByUserAndIsCompletedTrue(user).orElse(null);
    }
}

