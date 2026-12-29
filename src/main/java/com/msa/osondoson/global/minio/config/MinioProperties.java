package com.msa.osondoson.global.minio.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "minio")
public record MinioProperties(
    String minioEndpoint,
    String minioBucket,
    String minioAccessKey,
    String minioSecretKey,
    String minioProfilePath,
    String minioImagePath
) {}
