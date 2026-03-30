package edu.sm.blockcoding.controller;

import edu.sm.blockcoding.dto.TemplateDTO;
import edu.sm.blockcoding.dto.UserAccountDTO;
import edu.sm.blockcoding.service.MarketplaceService;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@Slf4j
@RestController
@RequestMapping("/api/marketplace")
@RequiredArgsConstructor
public class ApiController {

    private final MarketplaceService marketplaceService;

    /**
     * ChatGPT API를 사용하여 자연어를 블록으로 변환
     */
    @PostMapping("/generate-blocks")
    public ResponseEntity<Map<String, Object>> generateBlocks(
            @RequestBody Map<String, Object> request,
            HttpSession session) {
        
        String instruction = (String) request.get("instruction");
        
        if (instruction == null || instruction.trim().isEmpty()) {
            log.warn("Generate blocks request with empty instruction");
            Map<String, Object> response = new HashMap<>();
            response.put("error", "Instruction is required");
            return ResponseEntity.badRequest().body(response);
        }

        try {
            log.info("Generating blocks from AI: instruction length={}", instruction.length());
            // ChatGPT API 호출
            Map<String, Object> blocks = marketplaceService.generateBlocksFromAI(instruction);
            log.info("Blocks generated successfully: block count={}", blocks != null ? blocks.size() : 0);
            return ResponseEntity.ok(blocks);
        } catch (Exception e) {
            log.error("Failed to generate blocks", e);
            Map<String, Object> response = new HashMap<>();
            response.put("error", "Failed to generate blocks: " + e.getMessage());
            return ResponseEntity.status(500).body(response);
        }
    }

    /**
     * 블록을 파이썬 코드로 변환
     */
    @PostMapping("/generate-python")
    public ResponseEntity<Map<String, Object>> generatePython(
            @RequestBody Map<String, Object> request) {
        
        try {
            @SuppressWarnings("unchecked")
            java.util.List<Map<String, Object>> blocks = (java.util.List<Map<String, Object>>) request.get("blocks");
            @SuppressWarnings("unchecked")
            java.util.List<Map<String, Object>> blockTypes = (java.util.List<Map<String, Object>>) request.get("blockTypes");
            
            if (blocks == null || blocks.isEmpty()) {
                log.warn("Generate Python request with empty blocks");
                Map<String, Object> response = new HashMap<>();
                response.put("error", "Blocks are required");
                return ResponseEntity.badRequest().body(response);
            }

            log.info("Generating Python code: block count={}", blocks.size());
            String pythonCode = marketplaceService.generatePythonCode(blocks, blockTypes);
            log.info("Python code generated successfully: code length={}", pythonCode != null ? pythonCode.length() : 0);
            
            Map<String, Object> response = new HashMap<>();
            response.put("code", pythonCode);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            log.error("Failed to generate Python code", e);
            Map<String, Object> response = new HashMap<>();
            response.put("error", "Failed to generate Python code: " + e.getMessage());
            return ResponseEntity.status(500).body(response);
        }
    }

    /**
     * 템플릿 저장 (블록 에디터에서 호출)
     */
    @PostMapping("/templates")
    public ResponseEntity<Map<String, Object>> saveTemplate(
            @RequestBody Map<String, Object> request,
            HttpSession session) {
        
        // 로그인 확인
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            Map<String, Object> response = new HashMap<>();
            response.put("error", "로그인이 필요합니다.");
            return ResponseEntity.status(401).body(response);
        }

        String title = (String) request.get("title");
        String description = (String) request.get("description");
        Object blocks = request.get("blocks");
        Long userId = loginUser.getUserId();

        if (title == null || title.trim().isEmpty()) {
            Map<String, Object> response = new HashMap<>();
            response.put("error", "제목이 필요합니다.");
            return ResponseEntity.badRequest().body(response);
        }

        try {
            log.info("Saving template: userId={}, title={}", userId, title);
            // 블록 데이터와 연결 정보를 함께 저장
            com.fasterxml.jackson.databind.ObjectMapper objectMapper = 
                    new com.fasterxml.jackson.databind.ObjectMapper();
            
            java.util.Map<String, Object> blocksData = new java.util.HashMap<>();
            blocksData.put("blocks", blocks);
            
            // blockConnections 정보도 함께 저장
            Object blockConnections = request.get("blockConnections");
            if (blockConnections != null) {
                blocksData.put("blockConnections", blockConnections);
            }
            
            String blocksJson = objectMapper.writeValueAsString(blocksData);

            // 템플릿 생성
            TemplateDTO template = new TemplateDTO();
            template.setTitle(title);
            template.setDescription(description != null ? description : "");
            template.setBlocksData(blocksJson);
            template.setStatus("임시저장");
            template.setPrice(java.math.BigDecimal.ZERO);

            Long templateId = marketplaceService.createTemplateWithBlocks(
                    template, userId, blocksJson);
            
            log.info("Template saved successfully: templateId={}", templateId);

            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("templateId", templateId);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            log.error("Failed to save template", e);
            Map<String, Object> response = new HashMap<>();
            response.put("error", "템플릿 저장 실패: " + e.getMessage());
            return ResponseEntity.status(500).body(response);
        }
    }

    /**
     * 템플릿 불러오기 (블록 에디터에서 호출)
     */
    @GetMapping("/templates/{id}")
    public ResponseEntity<Map<String, Object>> loadTemplate(
            @PathVariable("id") Long id,
            HttpSession session) {
        
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        Long currentUserId = (loginUser != null) ? loginUser.getUserId() : null;

        try {
            log.info("Loading template: templateId={}, userId={}", id, currentUserId);
            java.util.Optional<TemplateDTO> templateOpt = 
                    marketplaceService.getTemplateById(id, currentUserId);
            
            if (templateOpt.isEmpty()) {
                log.warn("Template not found: templateId={}", id);
                Map<String, Object> response = new HashMap<>();
                response.put("error", "템플릿을 찾을 수 없습니다.");
                return ResponseEntity.status(404).body(response);
            }

            TemplateDTO template = templateOpt.get();
            log.info("Template loaded successfully: templateId={}, title={}", id, template.getTitle());
            
            // blocks_data를 파싱
            Object blocks = null;
            Object blockConnections = null;
            if (template.getBlocksData() != null && !template.getBlocksData().isEmpty()) {
                try {
                    com.fasterxml.jackson.databind.ObjectMapper objectMapper = 
                            new com.fasterxml.jackson.databind.ObjectMapper();
                    @SuppressWarnings("unchecked")
                    Map<String, Object> blocksData = objectMapper.readValue(
                            template.getBlocksData(), 
                            Map.class);
                    
                    blocks = blocksData.get("blocks");
                    blockConnections = blocksData.get("blockConnections");
                    
                    // 이전 형식 호환성 (blocks가 직접 배열인 경우)
                    if (blocks == null && blocksData instanceof java.util.List) {
                        blocks = blocksData;
                    }
                } catch (Exception e) {
                    // JSON 파싱 실패 시 빈 배열
                    blocks = new java.util.ArrayList<>();
                }
            }
            
            Map<String, Object> response = new HashMap<>();
            response.put("templateId", template.getTemplateId());
            response.put("title", template.getTitle());
            response.put("description", template.getDescription());
            response.put("blocks", blocks != null ? blocks : new java.util.ArrayList<>());
            if (blockConnections != null) {
                response.put("blockConnections", blockConnections);
            }
            
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            log.error("Failed to load template: templateId={}", id, e);
            Map<String, Object> response = new HashMap<>();
            response.put("error", "템플릿 로드 실패: " + e.getMessage());
            return ResponseEntity.status(500).body(response);
        }
    }

    /**
     * 로그인 상태 확인 (블록 에디터에서 사용)
     */
    @GetMapping("/check-auth")
    public ResponseEntity<Map<String, Object>> checkAuth(HttpSession session) {
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        Map<String, Object> response = new HashMap<>();
        if (loginUser != null) {
            response.put("authenticated", true);
            response.put("userId", loginUser.getUserId());
            response.put("displayName", loginUser.getDisplayName());
            return ResponseEntity.ok(response);
        } else {
            response.put("authenticated", false);
            return ResponseEntity.status(401).body(response);
        }
    }

    /**
     * 내 템플릿 목록 조회 (블록 에디터에서 사용)
     */
    @GetMapping("/my-templates")
    public ResponseEntity<Map<String, Object>> getMyTemplates(HttpSession session) {
        UserAccountDTO loginUser = (UserAccountDTO) session.getAttribute("loginUser");
        if (loginUser == null) {
            Map<String, Object> response = new HashMap<>();
            response.put("error", "로그인이 필요합니다.");
            return ResponseEntity.status(401).body(response);
        }

        try {
            log.info("Fetching user templates: userId={}", loginUser.getUserId());
            // 사용자의 모든 템플릿 조회
            java.util.List<TemplateDTO> templates = marketplaceService.getMyTemplates(
                    loginUser.getUserId(), null, "latest");
            
            log.info("User templates fetched: count={}", templates.size());
            
            // 필요한 정보만 추출
            java.util.List<Map<String, Object>> templateList = new java.util.ArrayList<>();
            for (TemplateDTO template : templates) {
                Map<String, Object> templateInfo = new HashMap<>();
                templateInfo.put("templateId", template.getTemplateId());
                templateInfo.put("title", template.getTitle());
                templateInfo.put("description", template.getDescription());
                templateInfo.put("status", template.getStatus());
                templateInfo.put("createdAt", template.getCreatedAt() != null ? 
                        template.getCreatedAt().toString() : null);
                templateList.add(templateInfo);
            }
            
            Map<String, Object> response = new HashMap<>();
            response.put("templates", templateList);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            log.error("Failed to fetch user templates: userId={}", loginUser.getUserId(), e);
            Map<String, Object> response = new HashMap<>();
            response.put("error", "템플릿 목록 조회 실패: " + e.getMessage());
            return ResponseEntity.status(500).body(response);
        }
    }
}
