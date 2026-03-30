package edu.sm.blockcoding.service;

import edu.sm.blockcoding.dto.UserAccountDTO;
import edu.sm.blockcoding.repository.UserAccountRepository;
import edu.sm.blockcoding.util.PasswordValidator;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.Optional;
import java.util.regex.Pattern;

@Slf4j
@Service
public class AuthService {

    private final UserAccountRepository userAccountRepository;
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();
    
    // 이메일 형식 검증 패턴
    private static final Pattern EMAIL_PATTERN = Pattern.compile(
        "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
    );

    public AuthService(UserAccountRepository userAccountRepository) {
        this.userAccountRepository = userAccountRepository;
    }

    /**
     * 로그인 시도
     */
    public UserAccountDTO login(String email, String rawPwd) {
        Optional<UserAccountDTO> optionalUser = userAccountRepository.findByEmail(email);

        if (optionalUser.isEmpty()) {
            return null;
        }

        UserAccountDTO user = optionalUser.get();

        if (!passwordEncoder.matches(rawPwd, user.getPasswordHash())) {
            return null;
        }

        return user;
    }

    /**
     * 이메일 중복 여부
     */
    public boolean isEmailTaken(String email) {
        return userAccountRepository.findByEmail(email).isPresent();
    }

    /**
     * 이메일 형식 검증
     */
    public boolean isValidEmail(String email) {
        if (email == null || email.trim().isEmpty()) {
            return false;
        }
        return EMAIL_PATTERN.matcher(email.trim()).matches();
    }
    
    /**
     * 회원 가입
     */
    public UserAccountDTO register(String email,
                                   String rawPwd,
                                   String displayName) {
        
        // 이메일 형식 검증
        if (!isValidEmail(email)) {
            throw new IllegalArgumentException("올바른 이메일 형식이 아닙니다.");
        }
        
        // 이메일 중복 확인
        if (isEmailTaken(email)) {
            throw new IllegalStateException("이미 사용 중인 이메일입니다.");
        }
        
        // 비밀번호 강도 검증
        String passwordError = PasswordValidator.validate(rawPwd);
        if (passwordError != null) {
            throw new IllegalArgumentException(passwordError);
        }
        
        // Display Name 검증
        if (displayName == null || displayName.trim().isEmpty()) {
            throw new IllegalArgumentException("이름을 입력해주세요.");
        }
        if (displayName.trim().length() > 50) {
            throw new IllegalArgumentException("이름은 50자 이하여야 합니다.");
        }

        log.info("Registering new user: email={}, displayName={}", email, displayName);
        
        UserAccountDTO user = new UserAccountDTO();
        user.setEmail(email.trim().toLowerCase());
        user.setPasswordHash(passwordEncoder.encode(rawPwd)); // BCrypt 해시로 저장
        String trimmedDisplayName = displayName.trim();
        user.setDisplayName(trimmedDisplayName);
        // 회원가입 시 username을 displayName으로 자동 설정
        user.setUsername(trimmedDisplayName);

        userAccountRepository.insert(user);
        
        log.info("User registered successfully: userId={}, username={}", user.getUserId(), user.getUsername());

        return user;
    }
}
