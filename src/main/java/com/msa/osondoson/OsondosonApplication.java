package com.msa.osondoson;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.ConfigurationPropertiesScan;

@SpringBootApplication
@ConfigurationPropertiesScan
public class OsondosonApplication {

	public static void main(String[] args) {
		SpringApplication.run(OsondosonApplication.class, args);
	}

}
