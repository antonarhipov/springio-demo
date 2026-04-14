package org.example.springio;

import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.CrudRepository;

import java.util.List;

public interface FactoryRepository extends CrudRepository<Factory, Long> {

    @Query("select f from Factory f where upper(f.name) like upper(?1)")
    List<Factory> find(String name);
}