package edu.sm.blockcoding.dto;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class TemplatePurchaseDTO {
    private Long purchaseId;
    private Long templateId;
    private Long buyerId;
    private Long sellerId;
    private BigDecimal price;
    private String paymentMethod;
    private String paymentStatus;
    private LocalDateTime purchasedAt;
    private LocalDateTime downloadedAt;
    private Integer downloadCount;
    
    // 조인된 데이터
    private TemplateDTO template;
    private UserAccountDTO buyer;
    private UserAccountDTO seller;
}

