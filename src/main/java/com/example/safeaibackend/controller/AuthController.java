package com.example.safeaibackend.controller;

import com.example.safeaibackend.dto.LoginRequest;
import com.example.safeaibackend.dto.LoginResponse;
import com.example.safeaibackend.dto.RegisterRequest;
import com.example.safeaibackend.model.Usuari;
import com.example.safeaibackend.repository.RolRepository;
import com.example.safeaibackend.repository.UsuariRepository;
import com.example.safeaibackend.service.JwtService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final UsuariRepository usuariRepository;
    private final RolRepository rolRepository;
    private final BCryptPasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final JwtService jwtService;

    public AuthController(UsuariRepository usuariRepository,
                          RolRepository rolRepository,
                          BCryptPasswordEncoder passwordEncoder,
                          AuthenticationManager authenticationManager,
                          JwtService jwtService) {
        this.usuariRepository = usuariRepository;
        this.rolRepository = rolRepository;
        this.passwordEncoder = passwordEncoder;
        this.authenticationManager = authenticationManager;
        this.jwtService = jwtService;
    }

    @PostMapping("/register")
    public ResponseEntity<?> register(@RequestBody RegisterRequest request) {
        if (usuariRepository.findByEmail(request.email()).isPresent()) {
            return ResponseEntity.status(HttpStatus.CONFLICT)
                    .body(Map.of("error", "El email ya está registrado"));
        }
        var rol = rolRepository.findByNom(request.rol())
                .orElse(null);
        if (rol == null) {
            return ResponseEntity.badRequest()
                    .body(Map.of("error", "Rol no válido: " + request.rol()));
        }

        Usuari usuari = new Usuari();
        usuari.setEmail(request.email());
        usuari.setPassword(passwordEncoder.encode(request.password()));
        usuari.setRol(rol);
        usuariRepository.save(usuari);

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(Map.of("id", usuari.getId(), "email", usuari.getEmail()));
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody LoginRequest request) {
        try {
            Authentication authentication = authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(request.email(), request.password()));
            Usuari usuari = (Usuari) authentication.getPrincipal();
            return ResponseEntity.ok(new LoginResponse(jwtService.generateToken(usuari)));
        } catch (AuthenticationException e) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("error", "Credenciales inválidas"));
        }
    }
}
