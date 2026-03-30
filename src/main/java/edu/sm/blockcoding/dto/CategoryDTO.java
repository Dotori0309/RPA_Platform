package edu.sm.blockcoding.dto;

import lombok.Data;
import java.time.LocalDateTime;

@Data
public class CategoryDTO {
    private Long categoryId;
    private String name;
    private String slug;
    private String description;
    private String icon;
    private Integer displayOrder;
    private LocalDateTime createdAt;
}

