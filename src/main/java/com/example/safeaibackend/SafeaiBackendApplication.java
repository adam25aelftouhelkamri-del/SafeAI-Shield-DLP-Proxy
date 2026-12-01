package com.example.safeaibackend;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Punto de entrada de la aplicación SafeAI Backend.
 * Arranca el contexto de Spring Boot y el servidor embebido.
 */
@SpringBootApplication
public class SafeaiBackendApplication {

	public static void main(String[] args) {
		SpringApplication.run(SafeaiBackendApplication.class, args);
	}

}
