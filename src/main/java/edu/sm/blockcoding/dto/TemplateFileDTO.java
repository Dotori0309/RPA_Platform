package edu.sm.blockcoding.dto;

import lombok.Data;
import java.time.LocalDateTime;

@Data
public class TemplateFileDTO {
    private Long fileId;
    private Long templateId;
    private String fileName;
    private String filePath;
    private Long fileSize;
    private String fileType;
    private Integer fileOrder;
    private Boolean isMain;
    private LocalDateTime createdAt;
}

