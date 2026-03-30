package edu.sm.blockcoding.controller;

import edu.sm.blockcoding.dto.*;
import edu.sm.blockcoding.service.MarketplaceService;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@Controller
@RequestMapping("/admin")
@RequiredArgsConstructor
public class AdminController {

    private final MarketplaceService marketplaceService;

    // 관리자 권한 확인
    private boolean isAdmin(HttpSession session) {
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        return loginUser != null && "ADMIN".equals(loginUser.getRole());
    }

    @GetMapping("/dashboard")
    public String dashboard(HttpSession session, Model model) {
        if (!isAdmin(session)) {
            return "redirect:/marketplace?error=관리자 권한이 필요합니다";
        }
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        
        // 통계 조회
        java.util.Map<String, Object> statistics = marketplaceService.getStatistics();
        
        model.addAttribute("loginUser", loginUser);
        model.addAttribute("statistics", statistics);
        
        return "admin/dashboard";
    }

    @GetMapping("/reports")
    public String reports(
            @RequestParam(value = "status", required = false) String status,
            HttpSession session,
            Model model) {
        
        if (!isAdmin(session)) {
            return "redirect:/marketplace?error=관리자 권한이 필요합니다";
        }
        
        List<ReportDTO> reports = marketplaceService.getReports(status);
        
        model.addAttribute("reports", reports);
        model.addAttribute("currentStatus", status);
        model.addAttribute("loginUser", (UserAccountDTO) session.getAttribute("loginUser"));
        
        return "admin/reports";
    }

    @PostMapping("/reports/{id}/process")
    public String processReport(
            @PathVariable("id") Long reportId,
            @RequestParam("status") String status,
            @RequestParam(value = "adminComment", required = false) String adminComment,
            HttpSession session) {
        
        if (!isAdmin(session)) {
            return "redirect:/marketplace?error=관리자 권한이 필요합니다";
        }
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        
        try {
            marketplaceService.processReport(reportId, loginUser.getUserId(), status, adminComment);
            return "redirect:/admin/reports?processed=true";
        } catch (RuntimeException e) {
            return "redirect:/admin/reports?error=" + e.getMessage();
        }
    }

    @GetMapping("/templates")
    public String templates(HttpSession session, Model model) {
        if (!isAdmin(session)) {
            return "redirect:/marketplace?error=관리자 권한이 필요합니다";
        }
        
        // TODO: 전체 템플릿 목록 조회 (관리자용)
        model.addAttribute("loginUser", (UserAccountDTO) session.getAttribute("loginUser"));
        
        return "admin/templates";
    }
}

