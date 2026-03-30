package edu.sm.blockcoding.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Set;
import java.util.UUID;

@Slf4j
@Service
public class FileStorageService {

    @Value("${file.upload.dir:uploads}")
    private String uploadDir;
    
    // 허용된 이미지 확장자
    private static final Set<String> ALLOWED_IMAGE_EXTENSIONS = Set.of("jpg", "jpeg", "png", "gif", "webp");
    
    // 허용된 템플릿 파일 확장자
    private static final Set<String> ALLOWED_TEMPLATE_EXTENSIONS = Set.of("py", "json", "zip", "txt", "js", "html");
    
    // 최대 파일 크기 (50MB)
    private static final long MAX_FILE_SIZE = 50 * 1024 * 1024;

    public String storeFile(MultipartFile file, String subDirectory) throws IOException {
        if (file.isEmpty()) {
            throw new IOException("파일이 비어있습니다.");
        }
        
        // 파일 크기 검증
        if (file.getSize() > MAX_FILE_SIZE) {
            throw new IOException("파일 크기가 너무 큽니다. 최대 50MB까지 업로드 가능합니다.");
        }

        // 파일 확장자 검증
        String originalFilename = file.getOriginalFilename();
        if (originalFilename == null || originalFilename.isEmpty()) {
            throw new IOException("파일명이 올바르지 않습니다.");
        }
        
        String extension = getFileExtension(originalFilename);
        if (extension == null || extension.isEmpty()) {
            throw new IOException("파일 확장자가 없습니다.");
        }
        
        // Path Traversal 공격 방지
        if (originalFilename.contains("..") || originalFilename.contains("/") || originalFilename.contains("\\")) {
            throw new IOException("잘못된 파일명입니다.");
        }
        
        // 확장자 검증 (서브디렉토리별로 다른 허용 목록 사용)
        Set<String> allowedExtensions = subDirectory.equals("thumbnails") || subDirectory.equals("avatars") || subDirectory.equals("community")
                ? ALLOWED_IMAGE_EXTENSIONS : ALLOWED_TEMPLATE_EXTENSIONS;
        
        if (!allowedExtensions.contains(extension.toLowerCase())) {
            throw new IOException("허용되지 않은 파일 형식입니다. 허용된 확장자: " + String.join(", ", allowedExtensions));
        }

        // 업로드 디렉토리 생성
        Path uploadPath = Paths.get(uploadDir, subDirectory).normalize();
        
        // Path Traversal 방지: uploadDir 밖으로 나가는 경로 차단
        Path basePath = Paths.get(uploadDir).normalize();
        if (!uploadPath.startsWith(basePath)) {
            throw new IOException("잘못된 경로입니다.");
        }
        
        if (!Files.exists(uploadPath)) {
            Files.createDirectories(uploadPath);
        }

        // 고유한 파일명 생성
        String uniqueFilename = UUID.randomUUID().toString() + "." + extension;

        // 파일 저장
        Path filePath = uploadPath.resolve(uniqueFilename).normalize();
        
        // 최종 경로 검증
        if (!filePath.startsWith(uploadPath)) {
            throw new IOException("잘못된 파일 경로입니다.");
        }
        
        Files.copy(file.getInputStream(), filePath, StandardCopyOption.REPLACE_EXISTING);
        
        log.info("File uploaded successfully: {}", filePath);

        // 웹에서 접근 가능한 경로 반환
        return "/uploads/" + subDirectory + "/" + uniqueFilename;
    }
    
    private String getFileExtension(String filename) {
        if (filename == null || filename.isEmpty()) {
            return null;
        }
        int lastDotIndex = filename.lastIndexOf(".");
        if (lastDotIndex == -1 || lastDotIndex == filename.length() - 1) {
            return null;
        }
        return filename.substring(lastDotIndex + 1).toLowerCase();
    }

    public Path loadFile(String filePath) {
        return Paths.get(uploadDir).resolve(filePath.replaceFirst("/uploads/", ""));
    }

    public void deleteFile(String filePath) throws IOException {
        if (filePath != null && filePath.startsWith("/uploads/")) {
            Path path = loadFile(filePath);
            if (Files.exists(path)) {
                Files.delete(path);
            }
        }
    }
}

