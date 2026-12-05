package md.impact.ecommerce.services;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import static org.mockito.ArgumentMatchers.any;

import org.mockito.Mock;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import org.springframework.security.crypto.password.PasswordEncoder;

import md.impact.ecommerce.dtos.AuthResponse;
import md.impact.ecommerce.dtos.RegisterRequest;
import md.impact.ecommerce.entities.RefreshToken;
import md.impact.ecommerce.entities.User;
import md.impact.ecommerce.security.JwtService;

@Mock UserRepository userRepository;
@Mock RefreshTokenRepository refreshTokenRepository;
@Mock PasswordEncoder passwordEncoder;
@Mock JwtService jwtService;

AuthService authService;

@org.junit.jupiter.api.BeforeEach
void setUp() {
    authService = new AuthService(userRepository, refreshTokenRepository, passwordEncoder, jwtService, 30);
}

@Test
void register_hashes_the_password_before_saving() {
    var req = new RegisterRequest("elev@impact.md", "parola-in-clar");
    when(userRepository.existsByEmail(req.email())).thenReturn(false);
    when(passwordEncoder.encode(req.password())).thenReturn("$2b$10$hash-fals-pentru-test");
    when(userRepository.save(any(User.class))).thenAnswer(invocation -> invocation.getArgument(0));
    when(jwtService.generate(any(User.class))).thenReturn("jwt-fals");
    when(refreshTokenRepository.save(any(RefreshToken.class))).thenAnswer(invocation -> invocation.getArgument(0));

    AuthResponse response = authService.register(req);

    ArgumentCaptor<User> captor = ArgumentCaptor.forClass(User.class);
    verify(userRepository).save(captor.capture());
    assertThat(captor.getValue().getPasswordHash()).isEqualTo("$2b$10$hash-fals-pentru-test");
    assertThat(captor.getValue().getPasswordHash()).isNotEqualTo(req.password());

    assertThat(response.email()).isEqualTo("elev@impact.md");
    assertThat(response.role()).isEqualTo("USER");
    assertThat(response.token()).isEqualTo("jwt-fals");
    assertThat(response.refreshToken()).isNotBlank();
}