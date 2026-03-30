package edu.sm.blockcoding.dto;

import lombok.Data;

import java.time.LocalDateTime;

@Data
public class UserAccountDTO {

    // app_user 테이블 컬럼
    //  user_id, email, password_hash, display_name, role, plan, created_at, updated_at
    //  bio, avatar_url, website, location, username, total_sales, template_count

    private Long userId;           // user_id (PK)
    private String email;           // email
    private String passwordHash;    // password_hash (BCrypt 해시)
    private String displayName;     // display_name
    private String role;            // role (USER, ADMIN)
    private String plan;            // plan (FREE, PRO)
    private String bio;             // bio (자기소개)
    private String avatarUrl;       // avatar_url
    private String website;         // website
    private String location;        // location
    private String username;        // username (URL용)
    private Double totalSales;      // total_sales
    private Integer templateCount;  // template_count
    private LocalDateTime createdAt; // created_at
    private LocalDateTime updatedAt; // updated_at
}
