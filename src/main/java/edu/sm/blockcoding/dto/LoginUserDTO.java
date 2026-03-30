package edu.sm.blockcoding.dto;

import lombok.Data;

import java.time.LocalDateTime;

@Data
public class LoginUserDTO {

    // user 테이블 컬럼 매핑
    private String userId;       // user_id
    private String userPwd;      // user_pwd (BCrypt 해시)
    private String userName;     // user_name
    private String userPhone;    // user_phone
    private LocalDateTime createdAt; // created_at
}
