package com.graphbuff.admin;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.ConfigurationPropertiesScan;

@SpringBootApplication
@ConfigurationPropertiesScan
public class GbAdminApplication {

    public static void main(String[] args) {
        SpringApplication.run(GbAdminApplication.class, args);
    }
}
