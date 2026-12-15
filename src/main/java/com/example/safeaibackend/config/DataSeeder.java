package com.example.safeaibackend.config;

import com.example.safeaibackend.model.Rol;
import com.example.safeaibackend.repository.RolRepository;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.stereotype.Component;

@Component
public class DataSeeder implements ApplicationRunner {

    private final RolRepository rolRepository;

    public DataSeeder(RolRepository rolRepository) {
        this.rolRepository = rolRepository;
    }

    @Override
    public void run(ApplicationArguments args) {
        if (rolRepository.count() == 0) {
            rolRepository.save(rol("ADMIN"));
            rolRepository.save(rol("USER"));
        }
    }

    private Rol rol(String nom) {
        Rol rol = new Rol();
        rol.setNom(nom);
        return rol;
    }
}
