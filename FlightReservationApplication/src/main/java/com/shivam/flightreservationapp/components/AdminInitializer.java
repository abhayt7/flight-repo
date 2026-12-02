package com.shivam.flightreservationapp.components;

import java.util.Set;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.stereotype.Component;
import org.springframework.security.crypto.password.PasswordEncoder;

import com.shivam.flightreservationapp.entities.User;
import com.shivam.flightreservationapp.repositories.UserRepository;

@Component
public class AdminInitializer {
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final String adminUsername;
    private final String adminPassword;

    public AdminInitializer(
            UserRepository userRepository,
            PasswordEncoder passwordEncoder,
            @Value("${app.bootstrap-admin.username:}") String adminUsername,
            @Value("${app.bootstrap-admin.password:}") String adminPassword) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.adminUsername = adminUsername;
        this.adminPassword = adminPassword;
    }

    @Bean
    CommandLineRunner initDefaultAdmin() {
        return args -> {
            boolean usernameProvided = adminUsername != null && !adminUsername.isBlank();
            boolean passwordProvided = adminPassword != null && !adminPassword.isBlank();
            if (!usernameProvided && !passwordProvided) {
                return; // No bootstrap administrator is created unless explicitly configured.
            }
            if (!usernameProvided || !passwordProvided) {
                throw new IllegalStateException("Both bootstrap admin username and password must be configured.");
            }
            if (userRepository.findByUsername(adminUsername).isEmpty()) {
                User admin = new User();
                admin.setUsername(adminUsername);
                admin.setPassword(passwordEncoder.encode(adminPassword));
                admin.setRoles(Set.of("ROLE_ADMIN", "ROLE_USER"));
                userRepository.save(admin);
            }
        };
    }
}
