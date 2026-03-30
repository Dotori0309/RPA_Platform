package edu.sm.blockcoding.exception;

import lombok.extern.slf4j.Slf4j;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.multipart.MaxUploadSizeExceededException;
import org.springframework.web.servlet.resource.NoResourceFoundException;

import java.io.IOException;

@Slf4j
@ControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(IllegalArgumentException.class)
    public String handleIllegalArgumentException(IllegalArgumentException e, Model model) {
        log.warn("Illegal argument: {}", e.getMessage());
        model.addAttribute("error", e.getMessage());
        return "error";
    }

    @ExceptionHandler(IllegalStateException.class)
    public String handleIllegalStateException(IllegalStateException e, Model model) {
        log.warn("Illegal state: {}", e.getMessage());
        model.addAttribute("error", e.getMessage());
        return "error";
    }

    @ExceptionHandler(IOException.class)
    public String handleIOException(IOException e, Model model) {
        log.error("IO error occurred", e);
        model.addAttribute("error", "파일 처리 중 오류가 발생했습니다: " + e.getMessage());
        return "error";
    }

    @ExceptionHandler(MaxUploadSizeExceededException.class)
    public String handleMaxUploadSizeExceededException(MaxUploadSizeExceededException e, Model model) {
        log.warn("File size exceeded: {}", e.getMessage());
        model.addAttribute("error", "파일 크기가 너무 큽니다. 최대 50MB까지 업로드 가능합니다.");
        return "error";
    }

    /**
     * 정적 리소스를 찾을 수 없는 경우 (이미지 등)
     * 로그 레벨을 낮춰서 조용히 처리하고 Spring이 404를 반환하도록 함
     */
    @ExceptionHandler(NoResourceFoundException.class)
    public void handleNoResourceFoundException(NoResourceFoundException e) throws NoResourceFoundException {
        // 이미지 파일 등 정적 리소스가 없는 경우는 일반적인 상황이므로 DEBUG 레벨로만 로깅
        if (e.getMessage() != null && (
                e.getMessage().contains("thumbnails") || 
                e.getMessage().contains("avatars") ||
                e.getMessage().contains("uploads"))) {
            log.debug("Static resource not found: {}", e.getMessage());
        } else {
            log.warn("Resource not found: {}", e.getMessage());
        }
        // Spring이 자동으로 404를 반환하도록 예외를 다시 던짐
        throw e;
    }

    @ExceptionHandler(RuntimeException.class)
    public String handleRuntimeException(RuntimeException e, Model model) {
        log.error("Runtime error occurred", e);
        model.addAttribute("error", "오류가 발생했습니다: " + e.getMessage());
        return "error";
    }

    @ExceptionHandler(Exception.class)
    public String handleException(Exception e, Model model) {
        log.error("Unexpected error occurred", e);
        model.addAttribute("error", "예상치 못한 오류가 발생했습니다. 관리자에게 문의해주세요.");
        return "error";
    }
}

