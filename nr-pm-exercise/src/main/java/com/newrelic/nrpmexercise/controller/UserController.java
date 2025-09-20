package com.newrelic.nrpmexercise.controller;

import com.newrelic.nrpmexercise.model.User;
import com.newrelic.nrpmexercise.service.UserService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Optional;
import java.util.concurrent.CompletableFuture;

/**
 * REST Controller for User operations
 * 
 * New Relic APM will monitor:
 * - HTTP request/response times
 * - Error rates and exceptions
 * - Database query performance
 * - Cache hit/miss ratios
 * - Business logic execution time
 */
@RestController
@RequestMapping("/api/users")
@CrossOrigin(origins = "*")
public class UserController {
    
    @Autowired
    private UserService userService;
    
    /**
     * Create a new user
     * POST /api/users
     */
    @PostMapping
    public ResponseEntity<User> createUser(@Valid @RequestBody User user) {
        try {
            User createdUser = userService.createUser(user);
            return ResponseEntity.status(HttpStatus.CREATED).body(createdUser);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }
    
    /**
     * Get user by ID
     * GET /api/users/{id}
     */
    @GetMapping("/{id}")
    public ResponseEntity<User> getUserById(@PathVariable Long id) {
        Optional<User> user = userService.getUserById(id);
        return user.map(ResponseEntity::ok)
                  .orElse(ResponseEntity.notFound().build());
    }
    
    /**
     * Get user by username
     * GET /api/users/username/{username}
     */
    @GetMapping("/username/{username}")
    public ResponseEntity<User> getUserByUsername(@PathVariable String username) {
        Optional<User> user = userService.getUserByUsername(username);
        return user.map(ResponseEntity::ok)
                  .orElse(ResponseEntity.notFound().build());
    }
    
    /**
     * Update user
     * PUT /api/users/{id}
     */
    @PutMapping("/{id}")
    public ResponseEntity<User> updateUser(@PathVariable Long id, @Valid @RequestBody User user) {
        try {
            user.setId(id);
            User updatedUser = userService.updateUser(user);
            return ResponseEntity.ok(updatedUser);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }
    
    /**
     * Delete user
     * DELETE /api/users/{id}
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteUser(@PathVariable Long id) {
        try {
            userService.deleteUser(id);
            return ResponseEntity.noContent().build();
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }
    
    /**
     * Get all users
     * GET /api/users
     */
    @GetMapping
    public ResponseEntity<List<User>> getAllUsers() {
        List<User> users = userService.getAllUsers();
        return ResponseEntity.ok(users);
    }
    
    /**
     * Search users by first name
     * GET /api/users/search?firstName={firstName}
     */
    @GetMapping("/search")
    public ResponseEntity<List<User>> searchUsersByFirstName(@RequestParam String firstName) {
        List<User> users = userService.searchUsersByFirstName(firstName);
        return ResponseEntity.ok(users);
    }
    
    /**
     * Get users created in last N days
     * GET /api/users/recent?days={days}
     */
    @GetMapping("/recent")
    public ResponseEntity<List<User>> getUsersCreatedInLastDays(@RequestParam(defaultValue = "7") int days) {
        List<User> users = userService.getUsersCreatedInLastDays(days);
        return ResponseEntity.ok(users);
    }
    
    /**
     * Get user statistics by email domain
     * GET /api/users/stats/domain?domain={domain}
     */
    @GetMapping("/stats/domain")
    public ResponseEntity<Long> getUserCountByEmailDomain(@RequestParam String domain) {
        long count = userService.getUserCountByEmailDomain(domain);
        return ResponseEntity.ok(count);
    }
    
    /**
     * Simulate high load scenario for testing
     * GET /api/users/load-test
     */
    @GetMapping("/load-test")
    public ResponseEntity<String> simulateHighLoad() {
        try {
            CompletableFuture<List<User>> future = userService.simulateHighLoadScenario();
            future.get(); // Wait for completion
            return ResponseEntity.ok("High load simulation completed");
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                               .body("High load simulation failed: " + e.getMessage());
        }
    }
    
    /**
     * Health check endpoint
     * GET /api/users/health
     */
    @GetMapping("/health")
    public ResponseEntity<String> healthCheck() {
        return ResponseEntity.ok("User service is healthy");
    }
}
