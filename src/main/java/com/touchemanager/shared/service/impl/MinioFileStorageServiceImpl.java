package com.touchemanager.shared.service.impl;

import com.touchemanager.shared.service.FileStorageService;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import software.amazon.awssdk.core.sync.RequestBody;
import software.amazon.awssdk.services.s3.S3Client;

import java.io.InputStream;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class MinioFileStorageServiceImpl implements FileStorageService {

    private final S3Client s3Client;

    @Value("${minio.bucket-name}")
    private String bucketName;

    @Override
    public String uploadFile(MultipartFile file, String directory) {
        String originalFilename = file.getOriginalFilename();
        String cleanOriginalName = originalFilename != null ? originalFilename.replaceAll("[^a-zA-Z0-9.-]", "_") : "file";
        String fileKey = directory + "/" + UUID.randomUUID().toString() + "_" + cleanOriginalName;

        try {
            s3Client.putObject(
                    b -> b.bucket(bucketName).key(fileKey).contentType(file.getContentType()),
                    RequestBody.fromBytes(file.getBytes()));
            return fileKey;
        } catch (Exception e) {
            throw new RuntimeException("Failed to upload file to storage", e);
        }
    }

    @Override
    public InputStream downloadFile(String key) {
        try {
            return s3Client.getObject(b -> b.bucket(bucketName).key(key));
        } catch (Exception e) {
            throw new RuntimeException("Failed to download file from storage", e);
        }
    }

    @Override
    public void deleteFile(String key) {
        try {
            s3Client.deleteObject(b -> b.bucket(bucketName).key(key));
        } catch (Exception e) {
            throw new RuntimeException("Failed to delete file from storage", e);
        }
    }
}
