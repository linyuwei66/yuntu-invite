package com.yuntu.invite.config;

import com.yuntu.invite.interceptor.AdminAuthInterceptor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import org.springframework.web.filter.CorsFilter;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class WebMvcConfig implements WebMvcConfigurer {

    @Autowired
    private AdminAuthInterceptor adminAuthInterceptor;

    /**
     * CORS 过滤器 (Bean 方式优先级最高)
     * 浏览器跨域调用后端公网 API 时会先过这个
     * 注意: allowCredentials=true 时 allowedOrigin 不能用 "*"
     *       我们用 Bearer Token 不用 Cookie, 所以关掉 allowCredentials
     */
    @Bean
    public CorsFilter corsFilter() {
        CorsConfiguration config = new CorsConfiguration();
        config.addAllowedOriginPattern("*");   // 允许所有来源
        config.addAllowedHeader("*");          // 允许所有请求头 (包含 Authorization)
        config.addAllowedMethod("*");          // 允许所有方法 (含 OPTIONS 预检)
        config.setMaxAge(3600);                // 预检缓存 1 小时
        // 注意: 不调 setAllowCredentials(true) - 我们用 Bearer Token, 不用 Cookie

        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", config);
        return new CorsFilter(source);
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        // 管理端鉴权拦截器
        registry.addInterceptor(adminAuthInterceptor)
                .addPathPatterns("/admin/**")
                .excludePathPatterns("/admin/auth/login", "/admin/auth/captcha");
    }
}
