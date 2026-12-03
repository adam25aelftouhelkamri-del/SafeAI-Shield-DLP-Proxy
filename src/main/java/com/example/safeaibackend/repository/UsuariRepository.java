package com.example.safeaibackend.repository;

import com.example.safeaibackend.model.Usuari;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UsuariRepository extends JpaRepository<Usuari, Long> {
}