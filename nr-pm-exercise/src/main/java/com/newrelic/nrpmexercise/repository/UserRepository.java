package com.newrelic.nrpmexercise.repository;

import com.newrelic.nrpmexercise.model.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * User Repository for database operations
 * New Relic APM will monitor these database queries for performance metrics
 */
@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    
    /**
     * Find user by username - will be monitored by New Relic for query performance
     */
    Optional<User> findByUsername(String username);
    
    /**
     * Find user by email - will be monitored by New Relic for query performance
     */
    Optional<User> findByEmail(String email);
    
    /**
     * Custom query to find users by first name - demonstrates custom query monitoring
     */
    @Query("SELECT u FROM User u WHERE u.firstName = :firstName")
    List<User> findByFirstName(@Param("firstName") String firstName);
    
    /**
     * Custom query to find users created in the last N days
     * This will help demonstrate time-based query performance monitoring
     */
    @Query("SELECT u FROM User u WHERE u.createdAt >= CURRENT_DATE - :days")
    List<User> findUsersCreatedInLastDays(@Param("days") int days);
    
    /**
     * Count users by email domain - demonstrates aggregation query monitoring
     */
    @Query("SELECT COUNT(u) FROM User u WHERE u.email LIKE %:domain%")
    long countByEmailDomain(@Param("domain") String domain);
}
