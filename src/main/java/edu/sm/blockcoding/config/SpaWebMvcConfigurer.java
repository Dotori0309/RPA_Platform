package edu.sm.blockcoding.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.io.ClassPathResource;
import org.springframework.core.io.Resource;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.ViewControllerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;
import org.springframework.web.servlet.resource.PathResourceResolver;

import java.io.IOException;
import java.nio.file.Paths;

@Configuration
public class SpaWebMvcConfigurer implements WebMvcConfigurer {

    @Value("${file.upload.dir:uploads}")
    private String uploadDir;

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        // 업로드된 파일 제공 (우선순위 최고)
        String uploadPath = Paths.get(uploadDir).toAbsolutePath().toString();
        registry.addResourceHandler("/uploads/**")
                .addResourceLocations("file:" + uploadPath + "/")
                .setCachePeriod(3600)
                .resourceChain(false);
        
        // Next.js 정적 리소스 (우선순위 높음)
        registry.addResourceHandler("/_next/**")
                .addResourceLocations("classpath:/static/_next/")
                .setCachePeriod(3600)
                .resourceChain(false);
        
        // 이미지 및 기타 정적 파일
        registry.addResourceHandler("/static/**", "/*.png", "/*.jpg", "/*.svg", "/*.ico", "/*.webp")
                .addResourceLocations("classpath:/static/")
                .setCachePeriod(3600)
                .resourceChain(false);

        // Next.js 관련 파일들 (script.js, .txt 등)
        registry.addResourceHandler("/*.js", "/*.txt", "/*.json")
                .addResourceLocations("classpath:/static/")
                .setCachePeriod(3600)
                .resourceChain(false);
        
        // SPA fallback (marketplace 경로 제외)
        registry.addResourceHandler("/**")
                .addResourceLocations("classpath:/static/")
                .resourceChain(true)
                .addResolver(new PathResourceResolver() {
                    @Override
                    protected Resource getResource(String resourcePath, Resource location) throws IOException {
                        // /marketplace로 시작하는 경로는 JSP 컨트롤러로 위임
                        if (resourcePath.startsWith("marketplace")) {
                            return null;
                        }
                        
                        // .txt로 끝나는 파일은 Next.js 관련 요청이므로 무시
                        if (resourcePath.endsWith(".txt")) {
                            return null;
                        }
                        
                        Resource requestedResource = location.createRelative(resourcePath);
                        // If the requested resource exists and is readable, serve it.
                        // Otherwise, fall back to serving index.html (Next.js SPA).
                        return requestedResource.exists() && requestedResource.isReadable() ? requestedResource
                                : new ClassPathResource("/static/index.html");
                    }
                });
    }

    @Override
    public void addViewControllers(ViewControllerRegistry registry) {
        // 루트 경로는 블록코딩 메인 페이지로
        registry.addViewController("/").setViewName("forward:/index.html");
    }
}
