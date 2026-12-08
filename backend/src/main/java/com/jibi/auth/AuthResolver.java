
package com.jibi.auth;

import org.springframework.graphql.data.method.annotation.Argument;
import org.springframework.graphql.data.method.annotation.MutationMapping;
import org.springframework.stereotype.Controller;

@Controller
public class AuthResolver {

    private final AuthService authService;

    public AuthResolver(AuthService authService) {
        this.authService = authService;
    }

    @MutationMapping
    public AuthService.AuthResponse register(
            @Argument String fullName,
            @Argument String email,
            @Argument String password
    ) {
        return authService.register(fullName, email, password);
    }

    @MutationMapping
    public AuthService.AuthResponse login(
            @Argument String email,
            @Argument String password
    ) {
        return authService.login(email, password);
    }
}
