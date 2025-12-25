package com.careerfit;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.data.jpa.repository.config.EnableJpaAuditing;

@SpringBootApplication
@EnableJpaAuditing
public class CareerPathwayApplication {

    public static void main(String[] args) {
        SpringApplication.run(CareerPathwayApplication.class, args);
    }
}

