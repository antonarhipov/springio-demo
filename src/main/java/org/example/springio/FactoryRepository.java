package org.example.springio;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface FactoryRepository extends JpaRepository<Factory, Long> {

    @Query("select f from Factory f where upper(f.name) like upper(?1)")
    List<Factory> findSimilar(String name);
}