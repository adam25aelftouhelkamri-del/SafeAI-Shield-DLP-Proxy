package com.example.safeaibackend.repository;

import com.example.safeaibackend.model.Rol;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface RolRepository extends JpaRepository<Rol, Long> {
    Optional<Rol> findByNom(String nom);
}
