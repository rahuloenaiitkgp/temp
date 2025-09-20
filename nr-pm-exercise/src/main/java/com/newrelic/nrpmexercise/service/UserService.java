package com.newrelic.nrpmexercise.service;

import com.newrelic.nrpmexercise.model.User;
import com.newrelic.nrpmexercise.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.CachePut;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ThreadLocalRandom;

/**
 * User Service with New Relic instrumentation
 * 
 * This service demonstrates:
 * - Database transaction monitoring
 * - Caching performance monitoring
 * - Custom business logic monitoring
 * - Error handling and exception tracking
 */
@Service
@Transactional
public class UserService {
    
    @Autowired
    private UserRepository userRepository;
    
    /**
     * Create a new user - monitored by New Relic for transaction performance
     */
    public User createUser(User user) {
        // Simulate some business logic processing time
        simulateProcessingDelay();
        
        return userRepository.save(user);
    }
    
    /**
     * Get user by ID with caching - New Relic monitors cache hit/miss ratios
     */
    @Cacheable(value = "users", key = "#id")
    public Optional<User> getUserById(Long id) {
        // Simulate database lookup delay
        simulateDatabaseDelay();
        return userRepository.findById(id);
    }
    
    /**
     * Get user by username with caching
     */
    @Cacheable(value = "users", key = "#username")
    public Optional<User> getUserByUsername(String username) {
        simulateDatabaseDelay();
        return userRepository.findByUsername(username);
    }
    
    /**
     * Update user - cache will be updated
     */
    @CachePut(value = "users", key = "#user.id")
    public User updateUser(User user) {
        simulateProcessingDelay();
        return userRepository.save(user);
    }
    
    /**
     * Delete user - cache will be evicted
     */
    @CacheEvict(value = "users", key = "#id")
    public void deleteUser(Long id) {
        userRepository.deleteById(id);
    }
    
    /**
     * Get all users - demonstrates bulk operation monitoring
     */
    public List<User> getAllUsers() {
        simulateDatabaseDelay();
        return userRepository.findAll();
    }
    
    /**
     * Search users by first name - demonstrates custom query monitoring
     */
    public List<User> searchUsersByFirstName(String firstName) {
        simulateDatabaseDelay();
        return userRepository.findByFirstName(firstName);
    }
    
    /**
     * Get users created in last N days - demonstrates time-based query monitoring
     */
    public List<User> getUsersCreatedInLastDays(int days) {
        simulateDatabaseDelay();
        return userRepository.findUsersCreatedInLastDays(days);
    }
    
    /**
     * Get user statistics - demonstrates aggregation query monitoring
     */
    public long getUserCountByEmailDomain(String domain) {
        simulateDatabaseDelay();
        return userRepository.countByEmailDomain(domain);
    }
    
    /**
     * Simulate high-load scenario for testing New Relic monitoring
     */
    @Transactional
    public CompletableFuture<List<User>> simulateHighLoadScenario() {
        return CompletableFuture.supplyAsync(() -> {
            try {
                // Simulate high CPU usage
                Thread.sleep(ThreadLocalRandom.current().nextInt(100, 500));
                
                // Simulate database intensive operation
                List<User> users = userRepository.findAll();
                
                // Simulate additional processing
                Thread.sleep(ThreadLocalRandom.current().nextInt(50, 200));
                
                return users;
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
                throw new RuntimeException("High load simulation interrupted", e);
            }
        });
    }
    
    /**
     * Simulate processing delay for realistic monitoring
     */
    private void simulateProcessingDelay() {
        try {
            Thread.sleep(ThreadLocalRandom.current().nextInt(10, 50));
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
    
    /**
     * Simulate database delay for realistic monitoring
     */
    private void simulateDatabaseDelay() {
        try {
            Thread.sleep(ThreadLocalRandom.current().nextInt(20, 100));
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}
