package org.example.springio;

import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@SpringBootApplication
public class Application {

    public static void main(String[] args) {
        SpringApplication.run(Application.class, args);
    }

}

@Component
class Runner implements CommandLineRunner {

    private final FactoryRepository factoryRepository;

    Runner(FactoryRepository factoryRepository) {
        this.factoryRepository = factoryRepository;
    }

    @Override
    @Transactional
    public void run(String... args) throws Exception {
        List<Factory> main = factoryRepository.findSimilar("main%");
        Factory factory = main.getFirst();
        factory.getMachines().forEach(machine -> {
            System.out.println("Machine: " + machine.getId() + " " + machine.getMachineType() + " " + machine.getStatus());
        });
    }
}
