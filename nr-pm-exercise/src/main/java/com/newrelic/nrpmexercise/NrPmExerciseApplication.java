package com.newrelic.nrpmexercise;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cache.annotation.EnableCaching;
import org.springframework.scheduling.annotation.EnableAsync;

/**
 * Main Spring Boot Application for New Relic PM Exercise
 * 
 * This application demonstrates:
 * - New Relic APM instrumentation
 * - Database operations with PostgreSQL
 * - RESTful API endpoints
 * - Caching mechanisms
 * - Error handling and monitoring
 */
@SpringBootApplication
@EnableCaching
@EnableAsync
public class NrPmExerciseApplication {

    public static void main(String[] args) {
        SpringApplication.run(NrPmExerciseApplication.class, args);
    }
}
