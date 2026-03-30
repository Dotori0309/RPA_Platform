package edu.sm.blockcoding.controller;

import edu.sm.blockcoding.dto.UserAccountDTO;
import edu.sm.blockcoding.service.AuthService;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

@Slf4j
@Controller
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;

    // 회원가입 폼 보여주기
    @GetMapping("/signup")
    public String signupForm() {
        return "auth/signup"; // /WEB-INF/views/auth/signup.jsp 이런 식으로 매핑 가정
    }

    // 회원가입 처리
    @PostMapping("/signup")
    public String signup(
            @RequestParam("email") String email,
            @RequestParam("password") String password,
            @RequestParam("displayName") String displayName,
            Model model
    ) {
        try {
            log.info("Signup attempt: email={}", email);
            UserAccountDTO user = authService.register(email, password, displayName);
            log.info("User registered successfully: userId={}, email={}", user.getUserId(), email);
            model.addAttribute("user", user);
            // 회원가입 성공 후 로그인 페이지로 이동
            return "redirect:/login";
        } catch (IllegalStateException | IllegalArgumentException e) {
            log.warn("Signup failed: email={}, error={}", email, e.getMessage());
            // JSP에서 사용하는 변수명으로 에러 메시지 전달
            model.addAttribute("signupError", e.getMessage());
            // 입력한 값 유지
            model.addAttribute("prevEmail", email);
            model.addAttribute("prevDisplayName", displayName);
            return "auth/signup";
        }
    }

    // 로그인 폼
    @GetMapping("/login")
    public String loginForm() {
        return "auth/login";
    }

    // 로그인 처리
    @PostMapping("/login")
    public String login(
            @RequestParam("email") String email,
            @RequestParam("password") String password,
            HttpSession session,
            Model model
    ) {
        log.info("Login attempt: email={}", email);
        UserAccountDTO user = authService.login(email, password);

        if (user == null) {
            log.warn("Login failed: email={}", email);
            model.addAttribute("error", "이메일 또는 비밀번호가 올바르지 않습니다.");
            // 입력한 이메일 유지
            model.addAttribute("prevEmail", email);
            return "auth/login";
        }

        // 세션에 로그인 유저 저장
        session.setAttribute("loginUser", user);
        log.info("User logged in successfully: userId={}, email={}", user.getUserId(), email);

        // 마켓플레이스로 리다이렉트
        return "redirect:/marketplace";
    }

    // 로그아웃 (GET과 POST 모두 지원)
    @RequestMapping(value = "/logout", method = {RequestMethod.GET, RequestMethod.POST})
    public String logout(HttpSession session) {
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser != null) {
            log.info("User logged out: userId={}, email={}", loginUser.getUserId(), loginUser.getEmail());
        }
        session.invalidate();
        return "redirect:/marketplace";
    }
}
