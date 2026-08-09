package com.resqcare;
import org.modelmapper.ModelMapper;
import org.modelmapper.convention.MatchingStrategies;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;

@SpringBootApplication
public class ResqcareApplication {

    public static void main(String[] args) {
        SpringApplication.run(ResqcareApplication.class, args);
        System.out.println("🚀 ResQCare Backend is running!");
        System.out.println("📍 http://localhost:8080");
    }

    @Bean
    public ModelMapper modelMapper() {
        ModelMapper mapper = new ModelMapper();
        mapper.getConfiguration()
                .setMatchingStrategy(MatchingStrategies.STRICT)
                .setAmbiguityIgnored(true);
        return mapper;
    }
}