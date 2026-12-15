package com.yuntu.invite.config;

import com.yuntu.invite.interceptor.AdminAuthInterceptor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import org.springframework.web.filter.CorsFilter;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/**
 * Web 层配置 (CORS + 拦截器)
 * CORS 用 CorsFilter Bean 方式 - 优先级高于 WebMvcConfigurer.addCorsMappings
 * 在 Filter 链最前面处理 OPTIONS 预检请求, 不会被拦截器拦住
 */
@Configuration
public class WebMvcConfig implements WebMvcConfigurer {

    @Autowired
    private AdminAuthInterceptor adminAuthInterceptor;

    /**
     * 最高优先级 CORS Filter - 在所有拦截器之前处理
     * OPTIONS 预检请求在这里就返回 204 + CORS headers, 不进入拦截器链
     */
    @Bean
    @Order(Ordered.HIGHEST_PRECEDENCE)
    public CorsFilter corsFilter() {
        CorsConfiguration config = new CorsConfiguration();
        config.addAllowedOriginPattern("*");     // 允许所有来源 (Sealos 前端)
        config.addAllowedHeader("*");            // 允许所有请求头 (含 Authorization)
        config.addAllowedMethod("*");            // 允许所有方法 (含 OPTIONS)
        config.setAllowCredentials(true);        // 允许带 Cookie/Token
        config.setMaxAge(3600L);                 // 预检缓存 1 小时 (long 适配 Boot 3.x)

        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", config);
        return new CorsFilter(source);
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        // 管理端鉴权拦截器 - 只拦 /admin/**
        registry.addInterceptor(adminAuthInterceptor)
                .addPathPatterns("/admin/**")
                .excludePathPatterns("/admin/auth/login", "/admin/auth/captcha");
    }
}
