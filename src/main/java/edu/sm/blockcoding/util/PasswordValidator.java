package edu.sm.blockcoding.util;

import java.util.regex.Pattern;

public class PasswordValidator {
    
    // 최소 8자, 최대 50자
    private static final int MIN_LENGTH = 8;
    private static final int MAX_LENGTH = 50;
    
    // 대문자 포함 패턴
    private static final Pattern UPPER_CASE_PATTERN = Pattern.compile("[A-Z]");
    
    // 소문자 포함 패턴
    private static final Pattern LOWER_CASE_PATTERN = Pattern.compile("[a-z]");
    
    // 숫자 포함 패턴
    private static final Pattern DIGIT_PATTERN = Pattern.compile("[0-9]");
    
    // 특수문자 포함 패턴
    private static final Pattern SPECIAL_CHAR_PATTERN = Pattern.compile("[!@#$%^&*()_+\\-=\\[\\]{};':\"\\\\|,.<>/?]");
    
    /**
     * 비밀번호 강도 검증
     * @param password 검증할 비밀번호
     * @return 검증 결과 메시지 (null이면 통과)
     */
    public static String validate(String password) {
        if (password == null || password.isEmpty()) {
            return "비밀번호를 입력해주세요.";
        }
        
        if (password.length() < MIN_LENGTH) {
            return "비밀번호는 최소 " + MIN_LENGTH + "자 이상이어야 합니다.";
        }
        
        if (password.length() > MAX_LENGTH) {
            return "비밀번호는 최대 " + MAX_LENGTH + "자까지 가능합니다.";
        }
        
        int strength = 0;
        StringBuilder missing = new StringBuilder();
        
        if (UPPER_CASE_PATTERN.matcher(password).find()) {
            strength++;
        } else {
            missing.append("대문자, ");
        }
        
        if (LOWER_CASE_PATTERN.matcher(password).find()) {
            strength++;
        } else {
            missing.append("소문자, ");
        }
        
        if (DIGIT_PATTERN.matcher(password).find()) {
            strength++;
        } else {
            missing.append("숫자, ");
        }
        
        if (SPECIAL_CHAR_PATTERN.matcher(password).find()) {
            strength++;
        } else {
            missing.append("특수문자, ");
        }
        
        // 최소 3가지 조합 필요
        if (strength < 3) {
            String missingStr = missing.toString();
            if (missingStr.endsWith(", ")) {
                missingStr = missingStr.substring(0, missingStr.length() - 2);
            }
            return "비밀번호는 대문자, 소문자, 숫자, 특수문자 중 최소 3가지를 포함해야 합니다. (현재 누락: " + missingStr + ")";
        }
        
        return null; // 검증 통과
    }
    
    /**
     * 비밀번호 강도 점수 계산 (0-4)
     */
    public static int calculateStrength(String password) {
        if (password == null || password.isEmpty()) {
            return 0;
        }
        
        int strength = 0;
        if (UPPER_CASE_PATTERN.matcher(password).find()) strength++;
        if (LOWER_CASE_PATTERN.matcher(password).find()) strength++;
        if (DIGIT_PATTERN.matcher(password).find()) strength++;
        if (SPECIAL_CHAR_PATTERN.matcher(password).find()) strength++;
        
        return strength;
    }
}

